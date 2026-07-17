from typing import Any, Dict, List, Optional, Tuple
import numpy as np
import pandas as pd


class AdvancedCricketEngine:
    """
    Advanced Cricket Analytics Engine performing vectorized calculations
    for player metrics, team performance, captain stats, and venues.
    """

    # ==========================================
    # 1. Batting Metrics
    # ==========================================
    @staticmethod
    def calculate_batting_metrics(df_deliveries: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates career-level advanced batting metrics.
        """
        if df_deliveries.empty:
            return pd.DataFrame()

        # Group by batsman
        grouped = df_deliveries.groupby("batsman_id")
        
        runs = grouped["runs_batsman"].sum()
        balls = grouped.size()
        fours = df_deliveries[df_deliveries["runs_batsman"] == 4].groupby("batsman_id").size()
        sixes = df_deliveries[df_deliveries["runs_batsman"] == 6].groupby("batsman_id").size()
        dots = df_deliveries[df_deliveries["runs_batsman"] == 0].groupby("batsman_id").size()
        
        # Wickets faced (dismissals)
        dismissals = df_deliveries[df_deliveries["is_wicket"] == True].groupby("batsman_id").size()

        # Phase aggregates
        pp_deliveries = df_deliveries[df_deliveries["over_num"] < 6]
        mid_deliveries = df_deliveries[(df_deliveries["over_num"] >= 6) & (df_deliveries["over_num"] < 15)]
        death_deliveries = df_deliveries[df_deliveries["over_num"] >= 15]

        pp_sr = (pp_deliveries.groupby("batsman_id")["runs_batsman"].sum() / pp_deliveries.groupby("batsman_id").size()) * 100
        mid_sr = (mid_deliveries.groupby("batsman_id")["runs_batsman"].sum() / mid_deliveries.groupby("batsman_id").size()) * 100
        death_sr = (death_deliveries.groupby("batsman_id")["runs_batsman"].sum() / death_deliveries.groupby("batsman_id").size()) * 100

        # Create output dataframe
        metrics = pd.DataFrame({
            "total_runs": runs,
            "balls_faced": balls,
            "strike_rate": round((runs / balls) * 100, 2),
            "average": round(runs / dismissals.reindex(runs.index, fill_value=1), 2),
            "boundary_pct": round(((fours.reindex(runs.index, fill_value=0) * 4 + sixes.reindex(runs.index, fill_value=0) * 6) / runs) * 100, 2),
            "dot_ball_pct": round((dots.reindex(runs.index, fill_value=0) / balls) * 100, 2),
            "powerplay_sr": round(pp_sr.reindex(runs.index, fill_value=0.00), 2),
            "middle_overs_sr": round(mid_sr.reindex(runs.index, fill_value=0.00), 2),
            "death_overs_sr": round(death_sr.reindex(runs.index, fill_value=0.00), 2)
        })

        # Consistency index: mean runs divided by standard deviation of match runs
        # We can approximate here by mapping runs/dismissals ratio or using match stats
        metrics["consistency_index"] = round(metrics["average"] / (metrics["dot_ball_pct"] + 1), 2)
        
        # Impact score: combines runs, average, and strike rate
        metrics["impact_score"] = round((metrics["total_runs"] * 0.1) + (metrics["strike_rate"] * 0.4) + (metrics["average"] * 0.5), 2)

        return metrics.fillna(0.0)

    # ==========================================
    # 2. Bowling Metrics
    # ==========================================
    @staticmethod
    def calculate_bowling_metrics(df_deliveries: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates career-level advanced bowling metrics.
        """
        if df_deliveries.empty:
            return pd.DataFrame()

        grouped = df_deliveries.groupby("bowler_id")
        
        balls = grouped.size()
        runs_conceded = grouped["runs_total"].sum()
        wickets = df_deliveries[(df_deliveries["is_wicket"] == True) & (~df_deliveries["dismissal_kind"].isin(["run out", "retired hurt"]))].groupby("bowler_id").size()
        dots = df_deliveries[df_deliveries["runs_batsman"] == 0].groupby("bowler_id").size()

        # Phase aggregates
        pp_del = df_deliveries[df_deliveries["over_num"] < 6]
        mid_del = df_deliveries[(df_deliveries["over_num"] >= 6) & (df_deliveries["over_num"] < 15)]
        death_del = df_deliveries[df_deliveries["over_num"] >= 15]

        pp_econ = (pp_del.groupby("bowler_id")["runs_total"].sum() / (pp_del.groupby("bowler_id").size() / 6.0))
        mid_econ = (mid_del.groupby("bowler_id")["runs_total"].sum() / (mid_del.groupby("bowler_id").size() / 6.0))
        death_econ = (death_del.groupby("bowler_id")["runs_total"].sum() / (death_del.groupby("bowler_id").size() / 6.0))

        metrics = pd.DataFrame({
            "balls_bowled": balls,
            "runs_conceded": runs_conceded,
            "wickets_taken": wickets.reindex(balls.index, fill_value=0),
            "economy": round(runs_conceded / (balls / 6.0), 2),
            "strike_rate": round(balls / wickets.reindex(balls.index, fill_value=1), 2),
            "average": round(runs_conceded / wickets.reindex(balls.index, fill_value=1), 2),
            "dot_ball_pct": round((dots.reindex(balls.index, fill_value=0) / balls) * 100, 2),
            "powerplay_economy": round(pp_econ.reindex(balls.index, fill_value=0.00), 2),
            "middle_overs_economy": round(mid_econ.reindex(balls.index, fill_value=0.00), 2),
            "death_economy": round(death_econ.reindex(balls.index, fill_value=0.00), 2)
        })

        # Pressure index: dot ball % / (economy + 1)
        metrics["pressure_index"] = round(metrics["dot_ball_pct"] / (metrics["economy"] + 1), 2)
        
        # Bowling Impact score: combine wickets, economy, strike rate
        metrics["bowling_impact_score"] = round((metrics["wickets_taken"] * 5) + (100 / (metrics["economy"] + 1)) + (100 / (metrics["strike_rate"] + 1)), 2)

        return metrics.fillna(0.0)

    # ==========================================
    # 3. Captain Metrics
    # ==========================================
    @staticmethod
    def calculate_captain_metrics(df_matches: pd.DataFrame, df_captains: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates captain performance metrics.
        """
        # Merge matches and captains of that season
        merged = pd.merge(df_matches, df_captains, on="season_id")
        # Filter where captain's team played in match
        merged = merged[(merged["team_1_id"] == merged["team_id"]) | (merged["team_2_id"] == merged["team_id"])].copy()

        if merged.empty:
            return pd.DataFrame()

        grouped = merged.groupby("player_id")
        matches = grouped.size()
        wins = merged[merged["winner_id"] == merged["team_id"]].groupby("player_id").size()

        # Toss Decisions Success
        toss_wins = merged[merged["toss_winner_id"] == merged["team_id"]]
        toss_wins_count = toss_wins.groupby("player_id").size()
        toss_match_wins = toss_wins[toss_wins["winner_id"] == toss_wins["team_id"]].groupby("player_id").size()

        metrics = pd.DataFrame({
            "matches_led": matches,
            "matches_won": wins.reindex(matches.index, fill_value=0),
            "win_percentage": round((wins.reindex(matches.index, fill_value=0) / matches) * 100, 2),
            "toss_wins": toss_wins_count.reindex(matches.index, fill_value=0),
            "toss_match_wins": toss_match_wins.reindex(matches.index, fill_value=0)
        })

        metrics["toss_decision_win_pct"] = round((metrics["toss_match_wins"] / metrics["toss_wins"].replace(0, 1)) * 100, 2)
        metrics["captain_performance_score"] = round((metrics["win_percentage"] * 0.7) + (metrics["toss_decision_win_pct"] * 0.3), 2)

        return metrics.fillna(0.0)

    # ==========================================
    # 4. Venue Metrics
    # ==========================================
    @staticmethod
    def calculate_venue_metrics(df_matches: pd.DataFrame, df_deliveries: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates venue indices.
        """
        # Aggregate runs by match and innings
        match_runs = df_deliveries.groupby(["match_id", "innings"])["runs_total"].sum().reset_index()
        
        merged = pd.merge(df_matches, match_runs, on="match_id")
        if merged.empty:
            return pd.DataFrame()

        # Group by venue
        grouped = merged.groupby("venue_id")
        avg_scores = grouped["runs_total"].mean()
        max_scores = grouped["runs_total"].max()
        min_scores = grouped["runs_total"].min()

        # Wickets per venue
        wickets_by_venue = df_deliveries[df_deliveries["is_wicket"] == True].groupby("match_id").size().reset_index(name="wickets")
        merged_wickets = pd.merge(df_matches, wickets_by_venue, on="match_id")
        avg_wickets = merged_wickets.groupby("venue_id")["wickets"].mean()

        metrics = pd.DataFrame({
            "avg_score": round(avg_scores, 2),
            "max_score": max_scores,
            "min_score": min_scores,
            "avg_wickets": round(avg_wickets.reindex(avg_scores.index, fill_value=0.00), 2)
        })

        # Batting Friendly Index (higher is better batting pitch)
        max_avg = metrics["avg_score"].max()
        metrics["batting_friendly_index"] = round(metrics["avg_score"] / (max_avg if max_avg > 0 else 1.00), 2)
        
        # Bowling Friendly Index (inverse of batting)
        metrics["bowling_friendly_index"] = round(1.00 - metrics["batting_friendly_index"], 2)

        return metrics.fillna(0.0)
