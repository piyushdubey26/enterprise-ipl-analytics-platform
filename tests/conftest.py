import os
import shutil
import tempfile
from pathlib import Path
import pandas as pd
import pytest
from sqlalchemy import create_engine

from src.utils.db_helper import DatabaseHelper


@pytest.fixture(scope="session", autouse=True)
def setup_test_env():
    """
    Sets up environment variables for testing.
    """
    os.environ["ENV"] = "testing"
    os.environ["LOG_LEVEL"] = "DEBUG"
    yield
    # Cleanup environment after tests
    os.environ.pop("ENV", None)


@pytest.fixture
def temp_dir():
    """
    Provides a temporary directory for file operations tests and cleans it up afterward.
    """
    temp_path = Path(tempfile.mkdtemp())
    yield temp_path
    if temp_path.exists():
        shutil.rmtree(temp_path)


@pytest.fixture
def mock_db_engine(monkeypatch):
    """
    Overrides the DatabaseHelper engine with an in-memory SQLite engine for tests.
    """
    # Create SQLite in-memory engine
    engine = create_engine("sqlite:///:memory:")
    
    # Monkeypatch the get_engine class method
    def mock_get_engine():
        return engine
        
    monkeypatch.setattr(DatabaseHelper, "get_engine", mock_get_engine)
    monkeypatch.setattr(DatabaseHelper, "_engine", engine)
    
    # Initialize some mock tables for testing
    with engine.connect() as conn:
        conn.execute(text("CREATE TABLE mock_table (id INTEGER, name TEXT)"))
    
    yield engine
    engine.dispose()


@pytest.fixture
def sample_match_df():
    """
    Provides a sample matches DataFrame for schema/validation tests.
    """
    return pd.DataFrame({
        "match_id": [1, 2, 3],
        "season": ["2008", "2009", "2010"],
        "team_1": ["Kolkata Knight Riders", "Chennai Super Kings", "Rajasthan Royals"],
        "team_2": ["Royal Challengers Bengaluru", "Mumbai Indians", "Delhi Capitals"],
        "winner": ["Kolkata Knight Riders", "Chennai Super Kings", "Rajasthan Royals"],
        "win_by_runs": [140, 20, 0]
    })


# Note: imported text inside helper to avoid module scope dependencies
from sqlalchemy import text
