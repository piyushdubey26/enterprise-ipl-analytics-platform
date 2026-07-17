from datetime import date
from pathlib import Path
import pandas as pd
import pytest
from sqlalchemy import text

from src.utils.exceptions import IPLException, DatabaseException, ValidationException, FileOperationException
from src.utils.date_helper import DateHelper
from src.utils.file_helper import FileHelper
from src.utils.validation_helper import ValidationHelper
from src.utils.db_helper import DatabaseHelper


# ==========================================
# 1. Test Custom Exceptions
# ==========================================
def test_custom_exceptions():
    """Verify custom exceptions handle message and details correctly."""
    with pytest.raises(IPLException) as excinfo:
        raise IPLException("Base error", "Extra details here")
    assert "Base error" in str(excinfo.value)
    assert "Extra details here" in str(excinfo.value)

    with pytest.raises(DatabaseException):
        raise DatabaseException("DB error")


# ==========================================
# 2. Test DateHelper
# ==========================================
def test_date_helper_parse():
    """Test date helper parser for multiple format inputs."""
    parsed = DateHelper.parse_date("2024-04-14")
    assert parsed == date(2024, 4, 14)

    parsed_slash = DateHelper.parse_date("14/04/2024")
    assert parsed_slash == date(2024, 4, 14)

    with pytest.raises(ValidationException):
        DateHelper.parse_date("invalid-date")


def test_date_helper_format():
    """Test date helper formatter."""
    d = date(2024, 4, 14)
    assert DateHelper.format_date(d) == "2024-04-14"
    assert DateHelper.format_date(d, "%d/%m/%Y") == "14/04/2024"


def test_date_helper_extract_season():
    """Test season extraction from various formats."""
    assert DateHelper.extract_season("2024-04-14") == "2024"
    assert DateHelper.extract_season(date(2008, 4, 18)) == "2008"


def test_date_helper_days_between():
    """Test difference calculation."""
    assert DateHelper.days_between("2024-04-10", "2024-04-15") == 5
    assert DateHelper.days_between(date(2024, 4, 10), date(2024, 4, 15)) == 5


# ==========================================
# 3. Test FileHelper
# ==========================================
def test_file_helper_json(temp_dir):
    """Test JSON reading and writing utilities."""
    filepath = temp_dir / "test.json"
    data = {"project": "IPL Analytics", "version": 1}
    
    FileHelper.write_json(filepath, data)
    assert filepath.is_file()

    read_data = FileHelper.read_json(filepath)
    assert read_data == data

    # Test error handling
    with pytest.raises(FileOperationException):
        FileHelper.read_json(temp_dir / "nonexistent.json")


def test_file_helper_csv(temp_dir):
    """Test CSV reading and writing with pandas integration."""
    filepath = temp_dir / "test.csv"
    df = pd.DataFrame({"col1": [1, 2], "col2": ["A", "B"]})

    FileHelper.write_csv(df, filepath)
    assert filepath.is_file()

    read_df = FileHelper.read_csv(filepath)
    assert list(read_df.columns) == ["col1", "col2"]
    assert len(read_df) == 2


# ==========================================
# 4. Test ValidationHelper
# ==========================================
def test_validation_helper_team():
    """Test team name validator."""
    assert ValidationHelper.validate_team("CSK") == "Chennai Super Kings"
    assert ValidationHelper.validate_team("Chennai Super Kings") == "Chennai Super Kings"

    with pytest.raises(ValidationException):
        ValidationHelper.validate_team("Unknown Team XI")


def test_validation_helper_season():
    """Test season validator."""
    assert ValidationHelper.validate_season("2008") == "2008"
    assert ValidationHelper.validate_season(2024) == "2024"

    with pytest.raises(ValidationException):
        ValidationHelper.validate_season("1999")  # IPL didn't exist then


def test_validation_helper_dataframe_schema(sample_match_df):
    """Test df column schema validator."""
    ValidationHelper.validate_dataframe_schema(sample_match_df, ["match_id", "season"])

    with pytest.raises(ValidationException):
        ValidationHelper.validate_dataframe_schema(sample_match_df, ["non_existent_column"])


def test_validation_helper_not_null(sample_match_df):
    """Test df column null checks."""
    ValidationHelper.validate_not_null(sample_match_df, ["match_id"])
    
    # Introduce null
    df_null = sample_match_df.copy()
    df_null.loc[0, "match_id"] = None
    
    with pytest.raises(ValidationException):
        ValidationHelper.validate_not_null(df_null, ["match_id"])


# ==========================================
# 5. Test DatabaseHelper
# ==========================================
def test_database_helper_mock(mock_db_engine):
    """
    Test SQL executions and pandas mapping using sqlite in-memory mock engine.
    """
    # Insert data via execute_query
    DatabaseHelper.execute_query(
        "INSERT INTO mock_table (id, name) VALUES (:id, :name)",
        {"id": 1, "name": "Test Entry"}
    )

    # Read back to dataframe
    df = DatabaseHelper.read_query_to_df("SELECT * FROM mock_table")
    assert len(df) == 1
    assert df.loc[0, "id"] == 1
    assert df.loc[0, "name"] == "Test Entry"

    # Write df back to a new table
    new_df = pd.DataFrame({"age": [25, 30], "role": ["batsman", "bowler"]})
    DatabaseHelper.write_df_to_table(new_df, "players", if_exists="replace")

    df_players = DatabaseHelper.read_query_to_df("SELECT * FROM players")
    assert len(df_players) == 2
    assert "role" in df_players.columns
