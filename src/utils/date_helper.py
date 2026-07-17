from datetime import datetime, date
from typing import Union, Optional
from src.config.constants import DATE_FORMAT_ISO, DATE_FORMAT_SLASH, DATE_FORMAT_DISPLAY
from src.utils.exceptions import ValidationException
from src.utils.logging import logger


class DateHelper:
    """
    Helper utility for parsing, formatting, and validating dates
    within the IPL Analytics Platform.
    """

    @staticmethod
    def parse_date(date_str: str) -> date:
        """
        Parses a date string into a datetime.date object.
        Supports standard ISO (YYYY-MM-DD) and slash (DD/MM/YYYY) formats.
        
        Args:
            date_str: The string representation of the date.
            
        Returns:
            datetime.date: The parsed date object.
            
        Raises:
            ValidationException: If the format is not recognized or invalid.
        """
        if not date_str or not isinstance(date_str, str):
            raise ValidationException(f"Invalid date input type: {type(date_str)}")
            
        date_str = date_str.strip()
        for fmt in (DATE_FORMAT_ISO, DATE_FORMAT_SLASH):
            try:
                return datetime.strptime(date_str, fmt).date()
            except ValueError:
                continue
                
        raise ValidationException(
            f"Unable to parse date '{date_str}'. Expected formats: YYYY-MM-DD or DD/MM/YYYY"
        )

    @staticmethod
    def format_date(dt: Union[date, datetime], format_pattern: str = DATE_FORMAT_ISO) -> str:
        """
        Formats a date or datetime object into a string representation.
        
        Args:
            dt: Date or datetime object.
            format_pattern: Target format string.
            
        Returns:
            str: Formatted date string.
        """
        if not isinstance(dt, (date, datetime)):
            raise ValidationException(f"Cannot format non-date object: {type(dt)}")
        return dt.strftime(format_pattern)

    @staticmethod
    def extract_season(dt: Union[str, date, datetime]) -> str:
        """
        Extracts the year (season) from a date.
        
        Args:
            dt: Date string, date object, or datetime object.
            
        Returns:
            str: 4-digit year as string.
        """
        if isinstance(dt, str):
            parsed_dt = DateHelper.parse_date(dt)
            return str(parsed_dt.year)
        elif isinstance(dt, (date, datetime)):
            return str(dt.year)
        else:
            raise ValidationException(f"Unsupported type for season extraction: {type(dt)}")

    @staticmethod
    def days_between(date_a: Union[str, date], date_b: Union[str, date]) -> int:
        """
        Calculates absolute number of days between two dates.
        
        Args:
            date_a: First date (string or date object).
            date_b: Second date (string or date object).
            
        Returns:
            int: Number of days between dates.
        """
        d1 = DateHelper.parse_date(date_a) if isinstance(date_a, str) else date_a
        d2 = DateHelper.parse_date(date_b) if isinstance(date_b, str) else date_b
        
        if not isinstance(d1, date) or not isinstance(d2, date):
            raise ValidationException("Inputs must be date strings or date/datetime objects")
            
        return abs((d2 - d1).days)

    @staticmethod
    def is_valid_date_string(date_str: str) -> bool:
        """
        Quick check if date string matches accepted formats.
        
        Args:
            date_str: Date string.
            
        Returns:
            bool: True if valid date string, False otherwise.
        """
        try:
            DateHelper.parse_date(date_str)
            return True
        except ValidationException:
            return False
