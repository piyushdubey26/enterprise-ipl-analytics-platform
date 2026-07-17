import io
import pandas as pd
from typing import Dict, List, Set, Tuple
from sqlalchemy import text

from src.utils.db_helper import DatabaseHelper
from src.utils.exceptions import DatabaseException, ETLException
from src.utils.logging import logger


class Loader:
    """
    Handles bulk loading of cleaned DataFrames into the normalized PostgreSQL database.
    Resolves entity IDs on-the-fly and supports incremental loading.
    """

    def __init__(self):
        # Cache dictionaries for lookups
        self.country_cache: Dict[str, int] = {}
        self.city_cache: Dict[str, int] = {}
        self.venue_cache: Dict[str, int] = {}
        self.team_cache: Dict[str, int] = {}
        self.player_cache: Dict[str, int] = {}
        self.role_cache: Dict[str, int] = {}

    def fetch_existing_match_ids(self) -> Set[int]:
        """
        Retrieves set of match IDs already present in the database.
        Allows filtering for incremental loading.
        """
        try:
            df = DatabaseHelper.read_query_to_df("SELECT match_id FROM ipl.matches")
            return set(df["match_id"].tolist())
        except Exception as e:
            logger.warning(f"Could not fetch existing match IDs (table might not exist yet): {str(e)}")
            return set()

    def load_lookup_tables(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> None:
        """
        Populates country, city, venue, team, role, and player tables, updating local caches.
        """
        logger.info("Seeding and caching lookup tables...")

        # 1. Countries (Standard Seed from DB, or extract unique countries from players if external source exists)
        # For simplicity, we seed standard countries and build cache
        try:
            df_countries = DatabaseHelper.read_query_to_df("SELECT country_id, country_name FROM ipl.countries")
            self.country_cache = dict(zip(df_countries["country_name"], df_countries["country_id"]))
            # Default fallback country
            if "India" not in self.country_cache:
                DatabaseHelper.execute_query("INSERT INTO ipl.countries (country_name) VALUES ('India') ON CONFLICT DO NOTHING")
                df_countries = DatabaseHelper.read_query_to_df("SELECT country_id, country_name FROM ipl.countries")
                self.country_cache = dict(zip(df_countries["country_name"], df_countries["country_id"]))
        except Exception as e:
            raise ETLException("Failed to cache countries lookup table", str(e))

        # 2. Cities
        try:
            # Extract unique cities from matches
            unique_cities = matches_df["city"].dropna().unique()
            india_id = self.country_cache.get("India", 1)
            
            for city in unique_cities:
                city_name = str(city).strip()
                if city_name and city_name not in self.city_cache:
                    DatabaseHelper.execute_query(
                        "INSERT INTO ipl.cities (city_name, country_id) VALUES (:name, :cid) ON CONFLICT DO NOTHING",
                        {"name": city_name, "cid": india_id}
                    )
            
            df_cities = DatabaseHelper.read_query_to_df("SELECT city_id, city_name FROM ipl.cities")
            self.city_cache = dict(zip(df_cities["city_name"], df_cities["city_id"]))
        except Exception as e:
            raise ETLException("Failed to load/cache cities", str(e))

        # 3. Venues
        try:
            # Extract unique venues and match them to cities
            unique_venues = matches_df[["venue", "city"]].dropna().drop_duplicates()
            for _, row in unique_venues.iterrows():
                venue_name = str(row["venue"]).strip()
                city_name = str(row["city"]).strip()
                city_id = self.city_cache.get(city_name, 1)
                
                DatabaseHelper.execute_query(
                    "INSERT INTO ipl.venues (venue_name, city_id) VALUES (:name, :cid) ON CONFLICT DO NOTHING",
                    {"name": venue_name, "cid": city_id}
                )
                
            df_venues = DatabaseHelper.read_query_to_df("SELECT venue_id, venue_name FROM ipl.venues")
            self.venue_cache = dict(zip(df_venues["venue_name"], df_venues["venue_id"]))
        except Exception as e:
            raise ETLException("Failed to load/cache venues", str(e))

        # 4. Teams
        try:
            df_teams = DatabaseHelper.read_query_to_df("SELECT team_id, team_name FROM ipl.teams")
            self.team_cache = dict(zip(df_teams["team_name"], df_teams["team_id"]))
        except Exception as e:
            raise ETLException("Failed to load/cache teams", str(e))

        # 5. Players (Collect unique player names from batsman, bowler, non_striker, fielder, pom)
        try:
            players_set = set()
            if "batsman" in deliveries_df.columns:
                players_set.update(deliveries_df["batsman"].dropna().unique())
            if "bowler" in deliveries_df.columns:
                players_set.update(deliveries_df["bowler"].dropna().unique())
            if "non_striker" in deliveries_df.columns:
                players_set.update(deliveries_df["non_striker"].dropna().unique())
            if "player_dismissed" in deliveries_df.columns:
                players_set.update(deliveries_df["player_dismissed"].dropna().unique())
            if "fielder" in deliveries_df.columns:
                players_set.update(deliveries_df["fielder"].dropna().unique())
            if "player_of_match" in matches_df.columns:
                players_set.update(matches_df["player_of_match"].dropna().unique())

            india_id = self.country_cache.get("India", 1)
            
            # Batch insertion for players to optimize performance
            players_list = [{"name": str(p).strip(), "cid": india_id} for p in players_set if str(p).strip() != ""]
            
            # Execute batch inserts
            # Standard player loading
            for chunk in [players_list[i:i+500] for i in range(0, len(players_list), 500)]:
                for p in chunk:
                    DatabaseHelper.execute_query(
                        "INSERT INTO ipl.players (player_name, country_id) VALUES (:name, :cid) ON CONFLICT DO NOTHING",
                        p
                    )

            df_players = DatabaseHelper.read_query_to_df("SELECT player_id, player_name FROM ipl.players")
            self.player_cache = dict(zip(df_players["player_name"], df_players["player_id"]))
            logger.info(f"Loaded and cached {len(self.player_cache)} players.")
        except Exception as e:
            raise ETLException("Failed to load/cache players", str(e))

    def load_matches(self, matches_df: pd.DataFrame, existing_ids: Set[int]) -> List[int]:
        """
        Loads matches table, filtering out matches that already exist.
        
        Returns:
            List[int]: List of match IDs that were newly loaded.
        """
        # Filter new matches
        new_matches_df = matches_df[~matches_df["match_id"].isin(existing_ids)].copy()
        if new_matches_df.empty:
            logger.info("No new matches to load.")
            return []

        logger.info(f"Loading {len(new_matches_df)} new matches to database...")
        new_ids = []
        try:
            for _, row in new_matches_df.iterrows():
                match_id = int(row["match_id"])
                
                # Resolve foreign keys
                venue_id = self.venue_cache.get(row["venue"])
                team_1_id = self.team_cache.get(row["team_1"])
                team_2_id = self.team_cache.get(row["team_2"])
                winner_id = self.team_cache.get(row["winner"]) if pd.notna(row["winner"]) else None
                pom_id = self.player_cache.get(row["player_of_match"]) if pd.notna(row["player_of_match"]) else None
                
                # If lookup resolutions fail, skip or log warnings
                if not venue_id or not team_1_id or not team_2_id:
                    logger.warning(f"Skipping match {match_id} due to missing lookup keys: venue={venue_id}, t1={team_1_id}, t2={team_2_id}")
                    continue

                DatabaseHelper.execute_query(
                    """
                    INSERT INTO ipl.matches (
                        match_id, season_id, match_date, venue_id, team_1_id, team_2_id,
                        result_type, win_margin, winner_id, player_of_match_id
                    ) VALUES (
                        :mid, :season, :mdate, :vid, :t1, :t2, :result, :margin, :winner, :pom
                    ) ON CONFLICT (match_id) DO NOTHING
                    """,
                    {
                        "mid": match_id,
                        "season": str(row["season"]),
                        "mdate": row["match_date"],
                        "vid": venue_id,
                        "t1": team_1_id,
                        "t2": team_2_id,
                        "result": row["result"] if pd.notna(row["result"]) else None,
                        "margin": int(row["win_margin"]) if pd.notna(row["win_margin"]) else 0,
                        "winner": winner_id,
                        "pom": pom_id
                    }
                )
                
                # Seed Toss details
                toss_winner_id = self.team_cache.get(row["toss_winner"]) if pd.notna(row["toss_winner"]) else None
                if toss_winner_id:
                    DatabaseHelper.execute_query(
                        """
                        INSERT INTO ipl.toss_details (match_id, toss_winner_id, toss_decision)
                        VALUES (:mid, :twinner, :tdecision) ON CONFLICT (match_id) DO NOTHING
                        """,
                        {
                            "mid": match_id,
                            "twinner": toss_winner_id,
                            "tdecision": row["toss_decision"] if pd.notna(row["toss_decision"]) else "field"
                        }
                    )
                new_ids.append(match_id)
            logger.info(f"Loaded matches successfully.")
            return new_ids
        except Exception as e:
            raise ETLException("Failed loading matches to database", str(e))

    def load_deliveries_bulk(self, deliveries_df: pd.DataFrame, new_match_ids: List[int]) -> None:
        """
        Uses PostgreSQL COPY protocol to bulk load deliveries for newly loaded matches.
        """
        # Filter deliveries to only match new match ids
        new_del_df = deliveries_df[deliveries_df["match_id"].isin(new_match_ids)].copy()
        if new_del_df.empty:
            logger.info("No new ball-by-ball deliveries to load.")
            return

        logger.info(f"Bulk loading {len(new_del_df)} delivery records...")
        
        try:
            # Map name columns to IDs
            new_del_df["batsman_id"] = new_del_df["batsman"].map(self.player_cache)
            new_del_df["non_striker_id"] = new_del_df["non_striker"].map(self.player_cache)
            new_del_df["bowler_id"] = new_del_df["bowler"].map(self.player_cache)
            new_del_df["dismissed_player_id"] = new_del_df["player_dismissed"].map(self.player_cache)
            new_del_df["fielder_id"] = new_del_df["fielder"].map(self.player_cache)

            # Drop missing essential rows
            new_del_df.dropna(subset=["batsman_id", "non_striker_id", "bowler_id"], inplace=True)
            
            # Map columns to target DDL schema
            new_del_df.rename(columns={
                "inning": "innings",
                "over": "over_num",
                "ball": "ball_num",
                "batsman_runs": "runs_batsman",
                "extra_runs": "runs_extras",
                "total_runs": "runs_total",
            }, inplace=True)

            # Set extra indicators
            new_del_df["is_wicket"] = new_del_df["dismissed_player_id"].notna()
            new_del_df["extra_type"] = new_del_df.apply(
                lambda r: "wides" if r.get("wide_runs", 0) > 0 else (
                    "noballs" if r.get("noball_runs", 0) > 0 else (
                        "byes" if r.get("bye_runs", 0) > 0 else (
                            "legbyes" if r.get("legbye_runs", 0) > 0 else (
                                "penalty" if r.get("penalty_runs", 0) > 0 else None
                            )
                        )
                    )
                ), axis=1
            )

            # Columns matching DB schema order
            db_columns = [
                "match_id", "innings", "over_num", "ball_num",
                "batsman_id", "non_striker_id", "bowler_id",
                "runs_batsman", "runs_extras", "runs_total",
                "extra_type", "is_wicket", "dismissal_kind",
                "dismissed_player_id", "fielder_id"
            ]

            final_df = new_del_df[db_columns].copy()
            
            # Convert float columns from mapping (which might have NaNs) back to nullable Int/Float representations
            # PostgreSQL COPY handles empty fields as NULL
            for col in ["dismissed_player_id", "fielder_id"]:
                final_df[col] = final_df[col].astype(pd.Int64Dtype())

            # Convert to TSV-like string buffer for COPY expert
            output = io.StringIO()
            final_df.to_csv(output, sep='\t', header=False, index=False, na_rep='\\N')
            output.seek(0)

            # Use COPY expert via Database Helper's raw connection
            engine = DatabaseHelper.get_engine()
            raw_conn = engine.raw_connection()
            try:
                with raw_conn.cursor() as cur:
                    # Execute bulk copy
                    cur.copy_expert(
                        "COPY ipl.ball_by_ball_deliveries (match_id, innings, over_num, ball_num, batsman_id, non_striker_id, bowler_id, runs_batsman, runs_extras, runs_total, extra_type, is_wicket, dismissal_kind, dismissed_player_id, fielder_id) FROM STDIN WITH CSV DELIMITER '\t' NULL '\\N'",
                        output
                    )
                raw_conn.commit()
                logger.info(f"Bulk loaded deliveries successfully.")
            except Exception as copy_err:
                raw_conn.rollback()
                raise ETLException("Copy expert failed for deliveries bulk load", str(copy_err))
            finally:
                raw_conn.close()

        except Exception as e:
            raise ETLException("Failed to bulk load deliveries to database", str(e))
