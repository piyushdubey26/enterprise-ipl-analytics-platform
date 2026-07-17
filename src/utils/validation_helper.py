from typing import List, Union
import pandas as pd

from src.config.constants import IPL_TEAMS, VALID_SEASONS
from src.utils.exceptions import ValidationException
from src.utils.logging import logger


class ValidationHelper:
    """
    Helper utility for verifying domain-specific schemas, teams,
    seasons, and generic data integrity constraints for the IPL Analytics Platform.
    """

    @staticmethod
    def validate_team(team_name: str) -> str:
        """
        Validates if a given team name is one of the recognized standard or historical IPL teams.
        If recognized, returns the canonical full name of the team.
        
        Args:
            team_name: Team name or abbreviation to validate.
            
        Returns:
            str: Canonical full team name.
            
        Raises:
            ValidationException: If the team is not recognized.
        """
        if not team_name or not isinstance(team_name, str):
            raise ValidationException(f"Invalid team name input type: {type(team_name)}")
            
        name_clean = team_name.strip()
        
        # Check abbreviations
        if name_clean in IPL_TEAMS:
            return IPL_TEAMS[name_clean]
            
        # Check full values
        for abbr, full_name in IPL_TEAMS.items():
            if name_clean.lower() == full_name.lower():
                return full_name
                
        raise ValidationException(
            f"Unrecognized IPL team: '{team_name}'. Must be a valid team name or abbreviation."
        )

    @staticmethod
    def validate_season(season: Union[str, int]) -> str:
        """
        Validates that a season string or integer corresponds to a valid IPL season (e.g. 2008 to current).
        
        Args:
            season: The season to validate (e.g. "2024" or 2024).
            
        Returns:
            str: Canonical string representation of the season year.
            
        Raises:
            ValidationException: If the season is invalid.
        """
        season_str = str(season).strip()
        if season_str not in VALID_SEASONS:
            raise ValidationException(
                f"Invalid season '{season}'. Must be a year string/integer within {VALID_SEASONS[0]} to {VALID_SEASONS[-1]}."
            )
        return season_str

    @staticmethod
    def validate_dataframe_schema(df: pd.DataFrame, expected_columns: List[str]) -> None:
        """
        Validates that a pandas DataFrame has all expected columns.
        
        Args:
            df: The pandas DataFrame to validate.
            expected_columns: List of column names that must exist.
            
        Raises:
            ValidationException: If any expected columns are missing.
        """
        if not isinstance(df, pd.DataFrame):
            raise ValidationException(f"Expected pandas DataFrame, got: {type(df)}")
            
        missing = [col for col in expected_columns if col not in df.columns]
        if missing:
            raise ValidationException(
                f"DataFrame schema validation failed. Missing expected columns: {missing}"
            )

    @staticmethod
    def validate_not_null(df: pd.DataFrame, columns: List[str]) -> None:
        """
        Validates that specific columns in a pandas DataFrame do not contain null values.
        
        Args:
            df: The pandas DataFrame.
            columns: List of columns to check for nulls.
            
        Raises:
            ValidationException: If any column contains null values.
        """
        ValidationHelper.validate_dataframe_schema(df, columns)
        
        for col in columns:
            null_count = df[col].isnull().sum()
            if null_count > 0:
                raise ValidationException(
                    f"Data integrity violation. Column '{col}' contains {null_count} null value(s)."
                )
