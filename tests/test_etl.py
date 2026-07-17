import pandas as pd
import pytest
from unittest.mock import patch, MagicMock

from src.utils.exceptions import ETLException, ValidationException
from src.etl.extract import Extractor
from src.etl.transform import Transformer
from src.etl.validate import Validator
from src.etl.quality import DataQualityAssurer
from src.etl.pipeline import ETLPipeline


# ==========================================
# 1. Extractor Tests
# ==========================================
def test_extractor_initialization(temp_dir):
    extractor = Extractor(raw_dir=temp_dir)
    assert extractor.raw_dir == temp_dir
    assert temp_dir.exists()


@patch("urllib.request.urlopen")
def test_extractor_download_success(mock_urlopen, temp_dir):
    extractor = Extractor(raw_dir=temp_dir)
    
    # Mock return bytes from server
    mock_response = MagicMock()
    mock_response.read.return_value = b"id,season,city\n1,2008,Mumbai\n"
    mock_urlopen.return_value.__enter__.return_value = mock_response
    
    path = extractor.download_dataset("test_matches", "http://example.com/matches.csv")
    assert path.is_file()
    assert path.name == "test_matches.csv"
    assert path.read_text() == "id,season,city\n1,2008,Mumbai\n"


# ==========================================
# 2. Transformer Tests
# ==========================================
def test_transformer_normalize_name():
    assert Transformer.normalize_name("  Sachin  Tendulkar  ") == "Sachin Tendulkar"
    assert Transformer.normalize_name(None) == ""
    assert Transformer.normalize_name(123) == ""


def test_transformer_clean_matches():
    transformer = Transformer()
    raw_df = pd.DataFrame({
        "id": [1, 1], # duplicate match ID
        "season": ["2008", 2008],
        "city": ["Bangalore", "Bangalore"],
        "date": ["2008-04-18", "2008-04-18"],
        "team1": ["Kolkata Knight Riders", "Kolkata Knight Riders"],
        "team2": ["RCB", "RCB"],
        "venue": ["M Chinnaswamy Stadium", "M Chinnaswamy Stadium"]
    })
    
    clean_df = transformer.clean_matches(raw_df)
    
    # Assert duplicate id removed
    assert len(clean_df) == 1
    # Check column mappings
    assert "match_id" in clean_df.columns
    # Check normalized team name
    assert clean_df.iloc[0]["team_2"] == "Royal Challengers Bengaluru"
    # Check standardized venue
    assert clean_df.iloc[0]["venue"] == "M. Chinnaswamy Stadium"


def test_transformer_clean_deliveries():
    transformer = Transformer()
    raw_df = pd.DataFrame({
        "match_id": [1],
        "inning": [1],
        "batting_team": ["PBKS"],
        "bowling_team": ["CSK"],
        "over": [1],
        "ball": [1],
        "batsman": ["  KL  Rahul "],
        "non_striker": ["CH Gayle"],
        "bowler": ["Harbhajan Singh"],
        "batsman_runs": [4],
        "extra_runs": [1],
        "total_runs": [0] # will be re-mapped to batsman + extra
    })
    
    clean_df = transformer.clean_deliveries(raw_df)
    
    assert clean_df.iloc[0]["batting_team"] == "Punjab Kings"
    assert clean_df.iloc[0]["batsman"] == "KL Rahul"
    assert clean_df.iloc[0]["total_runs"] == 5


# ==========================================
# 3. Validator Tests
# ==========================================
def test_validator_schema_checks():
    validator = Validator()
    matches_df = pd.DataFrame({"match_id": [1], "season": ["2008"], "team_1": ["CSK"], "team_2": ["MI"], "venue": ["Wankhede"]})
    deliveries_df = pd.DataFrame({"match_id": [1], "inning": [1], "batting_team": ["CSK"], "bowling_team": ["MI"], "batsman": ["Dhoni"], "bowler": ["Malinga"], "total_runs": [1]})
    
    # Should pass without raising exceptions
    assert validator.validate(matches_df, deliveries_df) is True


def test_validator_referential_integrity_fails():
    validator = Validator()
    matches_df = pd.DataFrame({"match_id": [1], "season": ["2008"], "team_1": ["CSK"], "team_2": ["MI"], "venue": ["Wankhede"]})
    
    # Delivery belongs to match 999 which doesn't exist in matches
    deliveries_df = pd.DataFrame({"match_id": [999], "inning": [1], "batting_team": ["CSK"], "bowling_team": ["MI"], "batsman": ["Dhoni"], "bowler": ["Malinga"], "total_runs": [1]})
    
    with pytest.raises(ValidationException) as excinfo:
        validator.validate(matches_df, deliveries_df)
    assert "Referential integrity failure" in str(excinfo.value)


# ==========================================
# 4. DataQualityAssurer Tests
# ==========================================
def test_quality_assurer_report():
    assurer = DataQualityAssurer()
    matches_df = pd.DataFrame({
        "match_id": [1, 2],
        "win_by_runs": [-5, 10], # -5 is an outlier/bug
        "win_by_wickets": [0, 0]
    })
    deliveries_df = pd.DataFrame({
        "match_id": [1, 1],
        "over": [0, 25], # 25 is invalid over
        "total_runs": [1, 12] # 12 runs off single ball is anomalous
    })
    
    report = assurer.verify_quality(matches_df, deliveries_df)
    
    assert report["status"] == "WARNING" # due to negative win margin
    assert "negative_win_by_runs_matches" in report["outliers"]["matches"]
    assert report["outliers"]["matches"]["negative_win_by_runs_matches"] == 1
    assert report["outliers"]["deliveries"]["excessive_single_ball_runs_deliveries"] == 1
    assert report["outliers"]["deliveries"]["invalid_over_numbers"] == 1
    assert "over" in report["missing_values"]["deliveries"] or len(report["missing_values"]["deliveries"]) == 0


# ==========================================
# 5. Pipeline Orchestrator Mock Tests
# ==========================================
@patch("src.etl.pipeline.Extractor.extract")
@patch("src.etl.pipeline.Loader.fetch_existing_match_ids")
@patch("src.etl.pipeline.Loader.load_lookup_tables")
@patch("src.etl.pipeline.Loader.load_matches")
@patch("src.etl.pipeline.Loader.load_deliveries_bulk")
@patch("src.utils.db_helper.DatabaseHelper.execute_query")
def test_pipeline_run_success(
    mock_execute, mock_load_del, mock_load_matches, mock_load_lookups, mock_fetch_ids, mock_extract
):
    # Mock extract dataframes
    m_raw = pd.DataFrame({
        "id": [1],
        "season": ["2008"],
        "date": ["2008-04-18"],
        "team1": ["CSK"],
        "team2": ["MI"],
        "venue": ["Wankhede"],
        "winner": ["CSK"],
        "player_of_match": ["Dhoni"],
        "toss_winner": ["CSK"],
        "toss_decision": ["bat"],
        "result": ["runs"],
        "win_by_runs": [10],
        "win_by_wickets": [0]
    })
    d_raw = pd.DataFrame({"match_id": [1], "inning": [1], "batting_team": ["CSK"], "bowling_team": ["MI"], "over": [1], "ball": [1], "batsman": ["Dhoni"], "non_striker": ["Raina"], "bowler": ["Malinga"], "batsman_runs": [1], "extra_runs": [0], "total_runs": [1]})
    
    mock_extract.return_value = (m_raw, d_raw)
    mock_fetch_ids.return_value = set()
    mock_load_matches.return_value = [1] # newly loaded match ID 1
    
    pipeline = ETLPipeline()
    res = pipeline.run()
    
    assert res["status"] == "SUCCESS"
    assert res["loaded_new_matches"] == 1
    mock_load_lookups.assert_called_once()
    mock_load_del.assert_called_once()
    mock_execute.assert_called_once() # sp_refresh_statistics call
