from typing import Any, Dict, List, Optional
from sqlalchemy.orm import Session
from sqlalchemy import text
from src.utils.exceptions import DatabaseException


class AnalyticsService:
    """
    Connects to PostgreSQL views and procedures to provide analytical feeds.
    """

    @staticmethod
    def get_batting_metrics(db: Session, limit: int = 10) -> List[Dict[str, Any]]:
        """
        Retrieves batting stats from player career summary.
        """
        query = """
            SELECT player_name, matches_played, total_runs, batting_average, batting_strike_rate
            FROM ipl.vw_player_career
            WHERE total_runs > 0
            ORDER BY total_runs DESC
            LIMIT :limit
        """
        try:
            res = db.execute(text(query), {"limit": limit})
            return [dict(row._mapping) for row in res.all()]
        except Exception as e:
            raise DatabaseException("Failed to fetch batting metrics", str(e))

    @staticmethod
    def get_bowling_metrics(db: Session, limit: int = 10) -> List[Dict[str, Any]]:
        """
        Retrieves bowling stats from player career summary.
        """
        query = """
            SELECT player_name, matches_played, total_wickets, bowling_economy, bowling_average
            FROM ipl.vw_player_career
            WHERE total_wickets > 0
            ORDER BY total_wickets DESC
            LIMIT :limit
        """
        try:
            res = db.execute(text(query), {"limit": limit})
            return [dict(row._mapping) for row in res.all()]
        except Exception as e:
            raise DatabaseException("Failed to fetch bowling metrics", str(e))

    @staticmethod
    def get_captain_performance(db: Session, limit: int = 10) -> List[Dict[str, Any]]:
        """
        Retrieves captain statistics.
        """
        query = """
            SELECT captain_name, matches_captained, matches_won, win_percentage
            FROM ipl.vw_captain_statistics
            ORDER BY win_percentage DESC, matches_captained DESC
            LIMIT :limit
        """
        try:
            res = db.execute(text(query), {"limit": limit})
            return [dict(row._mapping) for row in res.all()]
        except Exception as e:
            raise DatabaseException("Failed to fetch captain statistics", str(e))

    @staticmethod
    def get_venue_analysis(db: Session) -> List[Dict[str, Any]]:
        """
        Retrieves venue summary metrics.
        """
        query = """
            SELECT venue_name, city_name, matches_played, avg_first_innings_score, avg_second_innings_score, bat_first_win_percentage
            FROM ipl.vw_venue_summary
            ORDER BY matches_played DESC
        """
        try:
            res = db.execute(text(query))
            return [dict(row._mapping) for row in res.all()]
        except Exception as e:
            raise DatabaseException("Failed to fetch venue summary", str(e))

    @staticmethod
    def get_season_trends(db: Session) -> List[Dict[str, Any]]:
        """
        Retrieves season aggregates.
        """
        query = """
            SELECT season_id, total_matches, total_runs_scored, total_wickets_taken
            FROM ipl.vw_season_summary
            ORDER BY season_id DESC
        """
        try:
            res = db.execute(text(query))
            return [dict(row._mapping) for row in res.all()]
        except Exception as e:
            raise DatabaseException("Failed to fetch season trends", str(e))

    @staticmethod
    def get_fantasy_rankings(db: Session, limit: int = 10) -> List[Dict[str, Any]]:
        """
        Retrieves top fantasy scorers.
        """
        query = """
            SELECT player_name, team, total_fantasy_points
            FROM ipl.vw_fantasy_leaderboard
            WHERE season_rank <= 10
            ORDER BY total_fantasy_points DESC
            LIMIT :limit
        """
        try:
            res = db.execute(text(query), {"limit": limit})
            return [dict(row._mapping) for row in res.all()]
        except Exception as e:
            raise DatabaseException("Failed to fetch fantasy rankings", str(e))
