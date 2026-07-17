import numpy as np
import pandas as pd
import pytest
from unittest.mock import MagicMock

from src.analytics.eda import EDAProfiler
from src.analytics.statistics import StatisticalAnalyzer
from src.analytics.feature_engineering import FeatureEngineer
from src.analytics.player_analysis import PlayerAnalyzer
from src.analytics.team_analysis import TeamAnalyzer
from src.analytics.venue_analysis import VenueAnalyzer
from src.analytics.captain_analysis import CaptainAnalyzer
from src.analytics.season_analysis import SeasonAnalyzer
from src.analytics.match_analysis import MatchAnalyzer
from src.analytics.partnership_analysis import PartnershipAnalyzer
from src.analytics.batting_analysis import BattingAnalyzer
from src.analytics.bowling_analysis import BowlingAnalyzer
from src.analytics.fielding_analysis import FieldingAnalyzer
from src.analytics.fantasy_analysis import FantasyAnalyzer
from src.analytics.export import DataExporter


# ==========================================
# 1. Test EDAProfiler
# ==========================================
def test_eda_profiler_missing():
    df = pd.DataFrame({"runs": [10, None, 30], "wickets": [1, 2, None]})
    report = EDAProfiler.profile_missing_values(df)
    assert len(report) == 2
    assert report.loc["runs", "missing_count"] == 1


def test_eda_profiler_duplicates():
    df = pd.DataFrame({"id": [1, 1, 2]})
    res = EDAProfiler.profile_duplicates(df)
    assert res["has_duplicates"] is True
    assert res["duplicate_count"] == 2


def test_eda_profiler_distributions():
    # Normal distribution values
    df = pd.DataFrame({"runs": [100, 105, 95, 102, 98]})
    res = EDAProfiler.profile_distributions(df)
    assert "runs" in res.index


def test_eda_profiler_outliers():
    df = pd.DataFrame({"runs": [10, 12, 11, 13, 100, 9]})
    mask, metrics = EDAProfiler.detect_outliers_iqr(df, "runs")
    assert mask[4] == True # 100 is outlier
    assert metrics["upper_bound"] < 100


# ==========================================
# 2. Test StatisticalAnalyzer
# ==========================================
def test_statistical_analyzer_summary():
    s = pd.Series([10, 20, 30, 40, 50])
    res = StatisticalAnalyzer.calculate_summary_statistics(s)
    assert res["mean"] == 30.0
    assert res["std_dev"] > 0


def test_statistical_analyzer_hypothesis():
    # T-test
    s1 = pd.Series([10, 12, 11, 13, 14])
    s2 = pd.Series([20, 22, 21, 23, 24])
    t_res = StatisticalAnalyzer.perform_t_test(s1, s2)
    assert "t_statistic" in t_res
    assert t_res["significant"] is True # distinct groups

    # ANOVA
    groups = [pd.Series([10, 12]), pd.Series([20, 22]), pd.Series([30, 32])]
    anova_res = StatisticalAnalyzer.perform_anova(groups)
    assert "f_statistic" in anova_res

    # Chi-Square
    df = pd.DataFrame({
        "city": ["Mumbai", "Mumbai", "Delhi", "Delhi"],
        "decision": ["bat", "field", "bat", "field"]
    })
    chi_res = StatisticalAnalyzer.perform_chi_square_test(df, "city", "decision")
    assert "chi2_statistic" in chi_res

    # Regression
    df_reg = pd.DataFrame({
        "overs": [1, 2, 3, 4],
        "runs": [10, 18, 25, 30]
    })
    reg_res = StatisticalAnalyzer.perform_linear_regression(df_reg, "overs", "runs")
    assert "r_squared" in reg_res


# ==========================================
# 3. Test FeatureEngineer
# ==========================================
def test_feature_engineer_form():
    s = pd.Series([10, 20, 30])
    form = FeatureEngineer.calculate_form_index(s)
    assert len(form) == 3


def test_feature_engineer_consistency():
    s = pd.Series([10, 10, 10]) # zero std dev
    assert FeatureEngineer.calculate_consistency_score(s) == 0.0

    s2 = pd.Series([10, 15, 12, 18])
    assert FeatureEngineer.calculate_consistency_score(s2) > 0.0


def test_feature_engineer_win_probability():
    features = FeatureEngineer.calculate_win_probability_features(
        match_id=1,
        innings=2,
        over_num=10,
        ball_num=3,
        runs_scored=80,
        wickets_lost=3,
        target=160
    )
    assert features["balls_remaining"] == 57
    assert features["runs_required"] == 80
    assert features["required_run_rate"] > 0


# ==========================================
# 4. Test Player/Team/Venue/Captain Visualizations mocks
# ==========================================
def test_plotly_chart_generation_mocker():
    # Validate that we get Plotly Figures back
    df_career = pd.DataFrame({
        "player_name": ["Dhoni", "Virat"],
        "matches_played": [200, 220],
        "total_runs": [4500, 6000],
        "batting_average": [38.5, 37.2],
        "total_wickets": [0, 4],
        "catches_taken": [100, 80]
    })
    fig = PlayerAnalyzer.get_player_radar_chart(df_career, ["Dhoni", "Virat"])
    assert fig is not None
    assert "polar" in fig.layout


# ==========================================
# 5. Test Exporter
# ==========================================
def test_exporter_csv_and_parquet(temp_dir):
    df = pd.DataFrame({"col": [1, 2]})
    
    csv_path = temp_dir / "test.csv"
    parquet_path = temp_dir / "test.parquet"
    json_path = temp_dir / "test.json"
    excel_path = temp_dir / "test.xlsx"
    
    DataExporter.export_to_csv(df, csv_path)
    assert csv_path.is_file()
    
    DataExporter.export_to_parquet(df, parquet_path)
    assert parquet_path.is_file()
    
    DataExporter.export_to_json(df, json_path)
    assert json_path.is_file()
    
    DataExporter.export_to_excel(df, excel_path)
    assert excel_path.is_file()
