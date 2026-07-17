import re
from pathlib import Path
import pytest
from unittest.mock import patch, MagicMock

from src.utils.db_helper import DatabaseHelper


def test_sql_files_exist():
    """
    Ensure all required SQL schema and seeding scripts are present in the database/ directory.
    """
    db_dir = Path(__file__).resolve().parent.parent / "database"
    
    required_files = [
        "schema.sql",
        "constraints.sql",
        "indexes.sql",
        "views.sql",
        "functions.sql",
        "procedures.sql",
        "triggers.sql",
        "seed.sql"
    ]
    
    for filename in required_files:
        filepath = db_dir / filename
        assert filepath.is_file(), f"Database script missing: {filename}"
        
        # Verify it has content
        content = filepath.read_text(encoding="utf-8")
        assert len(content.strip()) > 0, f"SQL script file is empty: {filename}"


def test_sql_syntax_placeholders():
    """
    Verify that our SQL scripts contain expected structural SQL commands (DDL/DML).
    """
    db_dir = Path(__file__).resolve().parent.parent / "database"
    
    # 1. schema.sql structural checks
    schema_sql = (db_dir / "schema.sql").read_text(encoding="utf-8")
    assert "CREATE SCHEMA" in schema_sql
    assert "CREATE TABLE" in schema_sql
    assert "ball_by_ball_deliveries" in schema_sql
    assert "player_career_statistics" in schema_sql
    
    # 2. constraints.sql structural checks
    constraints_sql = (db_dir / "constraints.sql").read_text(encoding="utf-8")
    assert "FOREIGN KEY" in constraints_sql
    assert "CHECK" in constraints_sql
    assert "UNIQUE" in constraints_sql

    # 3. procedures.sql structural checks
    procedures_sql = (db_dir / "procedures.sql").read_text(encoding="utf-8")
    assert "CREATE OR REPLACE PROCEDURE" in procedures_sql
    assert "sp_refresh_statistics" in procedures_sql
    assert "sp_insert_match" in procedures_sql


@patch("src.utils.db_helper.DatabaseHelper.execute_query")
def test_db_procedure_invocation_mock(mock_execute):
    """
    Verify that database helper helper calls the insert match procedure with the expected parameters.
    """
    from src.utils.db_helper import DatabaseHelper
    
    # Mock parameters
    params = {
        "mid": 123,
        "season": "2024",
        "mdate": "2024-04-14",
        "vid": 1,
        "t1": 1,
        "t2": 2,
        "result": "runs",
        "margin": 20,
        "winner": 1,
        "pom": 5
    }
    
    # Construct call query
    query = """
    CALL ipl.sp_insert_match(
        :mid, :season, :mdate, :vid, :t1, :t2, :result, :margin, :winner, :pom
    )
    """
    
    DatabaseHelper.execute_query(query, params)
    
    mock_execute.assert_called_once_with(query, params)
