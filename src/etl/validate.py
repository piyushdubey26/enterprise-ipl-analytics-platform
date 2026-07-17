from typing import List, Tuple
import pandas as pd

from src.utils.exceptions import ValidationException
from src.utils.logging import logger
from src.utils.validation_helper import ValidationHelper


class Validator:
    """
    Validates structural integrity, data types, and logical relations
    of matches and deliveries DataFrames prior to ingestion.
    """

    def validate_schema(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> None:
        """
        Validates column names and existence for matches and deliveries.
        """
        required_matches = ["match_id", "season", "team_1", "team_2", "venue"]
        required_deliveries = ["match_id", "inning", "batting_team", "bowling_team", "batsman", "bowler", "total_runs"]

        logger.info("Validating schema columns...")
        # Check matches schema
        ValidationHelper.validate_dataframe_schema(matches_df, required_matches)
        # Check deliveries schema
        ValidationHelper.validate_dataframe_schema(deliveries_df, required_deliveries)

    def validate_types(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> None:
        """
        Validates the data types of key fields.
        """
        logger.info("Validating column datatypes...")

        # match_id type checks
        if not pd.api.types.is_integer_dtype(matches_df["match_id"]):
            raise ValidationException("matches 'match_id' column must contain integer identifiers")
        if not pd.api.types.is_integer_dtype(deliveries_df["match_id"]):
            raise ValidationException("deliveries 'match_id' column must contain integer identifiers")

        # runs type check
        if not pd.api.types.is_integer_dtype(deliveries_df["total_runs"]):
            raise ValidationException("deliveries 'total_runs' column must contain integer scores")

    def validate_referential_integrity(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> None:
        """
        Verifies referential constraints (e.g. deliveries mapping to valid match_ids).
        """
        logger.info("Checking referential integrity constraints...")

        # Gather unique match ids
        match_ids = set(matches_df["match_id"].tolist())
        delivery_ids = set(deliveries_df["match_id"].dropna().unique().tolist())

        # Check if deliveries contain matches not in the matches file
        orphans = delivery_ids - match_ids
        if orphans:
            raise ValidationException(
                f"Referential integrity failure: {len(orphans)} match_id(s) found in deliveries "
                f"do not exist in matches registry. Orphans: {list(orphans)[:5]}"
            )

    def validate(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> bool:
        """
        Runs the complete validator pipeline.
        
        Returns:
            bool: True if passes, raises ValidationException otherwise.
        """
        self.validate_schema(matches_df, deliveries_df)
        self.validate_types(matches_df, deliveries_df)
        self.validate_referential_integrity(matches_df, deliveries_df)
        logger.info("All ETL pre-load validations passed successfully.")
        return True
