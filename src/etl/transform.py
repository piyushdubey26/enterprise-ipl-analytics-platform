from typing import Tuple
import numpy as np
import pandas as pd

from src.config.constants import RAW_MATCHES_COLUMNS
from src.utils.date_helper import DateHelper
from src.utils.exceptions import ETLException
from src.utils.logging import logger
from src.utils.validation_helper import ValidationHelper


class Transformer:
    """
    Cleans, normalizes, and validates matches and deliveries datasets
    to prepare them for database insertion.
    """

    # Venue name mapping to standardize variations
    VENUE_STANDARDIZATION = {
        "M Chinnaswamy Stadium": "M. Chinnaswamy Stadium",
        "MA Chidambaram Stadium, Chepauk": "M. A. Chidambaram Stadium",
        "MA Chidambaram Stadium": "M. A. Chidambaram Stadium",
        "MA Chidambaram Stadium, Chepauk, Chennai": "M. A. Chidambaram Stadium",
        "Punjab Cricket Association Stadium, Mohali": "Punjab Cricket Association IS Bindra Stadium",
        "Punjab Cricket Association IS Bindra Stadium, Mohali": "Punjab Cricket Association IS Bindra Stadium",
        "Feroz Shah Kotla": "Arun Jaitley Stadium",
        "Feroz Shah Kotla Ground": "Arun Jaitley Stadium",
        "Eden Gardens, Kolkata": "Eden Gardens",
        "Wankhede Stadium, Mumbai": "Wankhede Stadium",
        "Rajiv Gandhi International Stadium, Uppal": "Rajiv Gandhi International Cricket Stadium",
        "Narendra Modi Stadium, Ahmedabad": "Narendra Modi Stadium",
        "Sardar Patel Stadium, Motera": "Narendra Modi Stadium",
    }

    # City corrections for missing entries
    VENUE_CITY_MAP = {
        "Dubai International Cricket Stadium": "Dubai",
        "Sharjah Cricket Stadium": "Sharjah",
        "M. Chinnaswamy Stadium": "Bengaluru",
        "M. A. Chidambaram Stadium": "Chennai",
    }

    @staticmethod
    def normalize_name(name: str) -> str:
        """
        Strips extra whitespace and standardizes player/umpire names.
        """
        if pd.isna(name) or not isinstance(name, str):
            return ""
        # Remove multiple spaces, tabs, and strip outer spaces
        return " ".join(name.split()).strip()

    def clean_matches(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Normalizes matches DataFrame columns, names, dates, and removes duplicates.
        """
        logger.info("Transforming matches dataset...")
        try:
            m_df = df.copy()

            # Remove absolute duplicates
            m_df.drop_duplicates(subset=["id"], keep="first", inplace=True)

            # Map raw columns to standardized names
            # Only map columns that actually exist in the dataframe to prevent KeyError
            existing_cols_map = {k: v for k, v in RAW_MATCHES_COLUMNS.items() if k in m_df.columns}
            m_df.rename(columns=existing_cols_map, inplace=True)

            # 1. Clean Seasons
            m_df["season"] = m_df["season"].apply(
                lambda s: ValidationHelper.validate_season(s) if pd.notna(s) else ""
            )

            # 2. Normalize and clean dates
            m_df["match_date"] = m_df["match_date"].apply(
                lambda d: DateHelper.parse_date(str(d)) if pd.notna(d) else None
            )

            # 3. Clean and standardize Team names
            for col in ["team_1", "team_2", "toss_winner", "winner"]:
                if col in m_df.columns:
                    m_df[col] = m_df[col].apply(
                        lambda t: ValidationHelper.validate_team(t) if pd.notna(t) and str(t).strip() != "" else None
                    )

            # 4. Standardize Venues names
            if "venue" in m_df.columns:
                m_df["venue"] = m_df["venue"].apply(
                    lambda v: self.VENUE_STANDARDIZATION.get(self.normalize_name(v), self.normalize_name(v)) if pd.notna(v) else ""
                )

            # 5. Handle missing cities based on venue mapping
            if "city" in m_df.columns and "venue" in m_df.columns:
                m_df["city"] = m_df.apply(
                    lambda row: self.VENUE_CITY_MAP.get(row["venue"], row["city"]) if pd.isna(row["city"]) else row["city"],
                    axis=1
                ).apply(self.normalize_name)

            # 6. Normalize player and umpire names
            for col in ["player_of_match", "umpire_1", "umpire_2", "umpire_3"]:
                if col in m_df.columns:
                    m_df[col] = m_df[col].apply(lambda p: self.normalize_name(p) if pd.notna(p) else None)

            # 7. Fill missing scores/margins
            if "win_by_runs" in m_df.columns:
                m_df["win_by_runs"] = m_df["win_by_runs"].fillna(0).astype(int)
            if "win_by_wickets" in m_df.columns:
                m_df["win_by_wickets"] = m_df["win_by_wickets"].fillna(0).astype(int)

            return m_df
        except Exception as e:
            raise ETLException("Transformation failed for matches data", str(e))

    def clean_deliveries(self, df: pd.DataFrame) -> pd.DataFrame:
        """
        Normalizes ball-by-ball deliveries DataFrame, formats names, and validates score runs.
        """
        logger.info("Transforming deliveries dataset...")
        try:
            d_df = df.copy()

            # Normalize Team Names in deliveries
            for col in ["batting_team", "bowling_team"]:
                if col in d_df.columns:
                    d_df[col] = d_df[col].apply(
                        lambda t: ValidationHelper.validate_team(t) if pd.notna(t) else None
                    )

            # Normalize player names (batsman, bowler, non-striker, dismissed, fielder)
            player_cols = ["batsman", "non_striker", "bowler", "player_dismissed", "fielder"]
            for col in player_cols:
                if col in d_df.columns:
                    d_df[col] = d_df[col].apply(lambda p: self.normalize_name(p) if pd.notna(p) else None)

            # Clean dismissal kind
            if "dismissal_kind" in d_df.columns:
                d_df["dismissal_kind"] = d_df["dismissal_kind"].apply(
                    lambda k: self.normalize_name(k).lower().replace("_", " ") if pd.notna(k) else None
                )

            # Clean and validate integers for runs
            run_cols = ["wide_runs", "bye_runs", "legbye_runs", "noball_runs", "penalty_runs", "batsman_runs", "extra_runs", "total_runs"]
            for col in run_cols:
                if col in d_df.columns:
                    d_df[col] = d_df[col].fillna(0).astype(int)

            # Map total runs explicitly if mismatch found
            if all(c in d_df.columns for c in ["batsman_runs", "extra_runs", "total_runs"]):
                d_df["total_runs"] = d_df["batsman_runs"] + d_df["extra_runs"]

            return d_df
        except Exception as e:
            raise ETLException("Transformation failed for deliveries data", str(e))

    def transform(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> Tuple[pd.DataFrame, pd.DataFrame]:
        """
        Runs complete cleaning pipeline for matches and deliveries.
        """
        clean_m = self.clean_matches(matches_df)
        clean_d = self.clean_deliveries(deliveries_df)
        return clean_m, clean_d
