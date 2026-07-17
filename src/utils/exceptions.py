"""
Custom reusable exception classes for the IPL Analytics Platform.
Provides clean and distinct exceptions for database, validation, ETL, and file operations.
"""

class IPLException(Exception):
    """Base exception class for the IPL Analytics Platform."""
    def __init__(self, message: str, details: str = None):
        super().__init__(message)
        self.message = message
        self.details = details

    def __str__(self):
        if self.details:
            return f"{self.message} (Details: {self.details})"
        return self.message


class DatabaseException(IPLException):
    """Exception raised for database connection, query, or transaction failures."""
    pass


class ValidationException(IPLException):
    """Exception raised when input data or parameters fail validation checks."""
    pass


class ETLException(IPLException):
    """Exception raised during extract, transform, or load processes."""
    pass


class FileOperationException(IPLException):
    """Exception raised when file read, write, or resolution operations fail."""
    pass
