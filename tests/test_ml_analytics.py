import io
import pandas as pd
import pytest
from fastapi.testclient import TestClient

from src.analytics.cricket_engine import AdvancedCricketEngine
from src.machine_learning.models import MLTrainingPipeline
from src.prediction.predictor import CricketPredictor
from src.analytics.advanced_export import AdvancedExporter
from src.api.main import app


@pytest.fixture
def client():
    return TestClient(app)


# ==========================================
# 1. Test Advanced Cricket Engine Calculations
# ==========================================
def test_cricket_engine_batting_metrics():
    df_del = pd.DataFrame([
        {"batsman_id": 1, "runs_batsman": 4, "runs_total": 4, "over_num": 2, "is_wicket": False},
        {"batsman_id": 1, "runs_batsman": 6, "runs_total": 6, "over_num": 8, "is_wicket": False},
        {"batsman_id": 1, "runs_batsman": 0, "runs_total": 0, "over_num": 18, "is_wicket": True},
        {"batsman_id": 2, "runs_batsman": 1, "runs_total": 2, "over_num": 4, "is_wicket": False}
    ])
    res = AdvancedCricketEngine.calculate_batting_metrics(df_del)
    assert len(res) == 2
    assert res.loc[1, "total_runs"] == 10
    assert res.loc[1, "strike_rate"] == 333.33
    assert res.loc[1, "powerplay_sr"] == 400.00
    assert res.loc[1, "death_overs_sr"] == 0.00


def test_cricket_engine_bowling_metrics():
    df_del = pd.DataFrame([
        {"bowler_id": 1, "runs_batsman": 1, "runs_total": 2, "over_num": 1, "is_wicket": True, "dismissal_kind": "caught"},
        {"bowler_id": 1, "runs_batsman": 0, "runs_total": 0, "over_num": 16, "is_wicket": False, "dismissal_kind": None}
    ])
    res = AdvancedCricketEngine.calculate_bowling_metrics(df_del)
    assert len(res) == 1
    assert res.loc[1, "wickets_taken"] == 1
    assert res.loc[1, "dot_ball_pct"] == 50.00


# ==========================================
# 2. Test ML Training Pipeline
# ==========================================
def test_ml_pipeline_winner():
    X = pd.DataFrame({"feat1": [1.0, 2.0, 1.5, 3.0, 2.2, 1.8, 2.5, 2.7, 3.1, 1.2]})
    y = pd.Series([1, 0, 1, 0, 1, 0, 1, 0, 1, 0])
    model, metrics = MLTrainingPipeline.train_match_winner_model(X, y)
    assert model is not None
    assert "auc" in metrics


def test_ml_pipeline_regressor():
    X = pd.DataFrame({"feat1": [1.0, 2.0, 1.5, 3.0, 2.2, 1.8, 2.5, 2.7, 3.1, 1.2]})
    y = pd.Series([10.0, 20.0, 15.0, 30.0, 22.0, 18.0, 25.0, 27.0, 31.0, 12.0])
    model, metrics = MLTrainingPipeline.train_player_score_regressor(X, y)
    assert model is not None
    assert "r2" in metrics


# ==========================================
# 3. Test Inferences & Fantasy Recommendations
# ==========================================
def test_predictor_inferences():
    predictor = CricketPredictor(None, None)
    out = predictor.predict_match_winner(pd.DataFrame([{"feat": 1.0}]))
    assert "win_probability" in out

    out_p = predictor.predict_player_runs_and_wickets(pd.DataFrame([{"feat": 1.0}]))
    assert "predicted_runs" in out_p


def test_predictor_dream11():
    df_players = pd.DataFrame([
        {"player_id": 1, "player_name": "Player A"},
        {"player_id": 2, "player_name": "Player B"}
    ])
    df_preds = pd.DataFrame([
        {"player_id": 1, "predicted_score": 80.0, "price_in_crores": 10.0, "consistency": 8.0},
        {"player_id": 2, "predicted_score": 50.0, "price_in_crores": 5.0, "consistency": 9.0}
    ])
    rec = CricketPredictor.get_dream11_selections(df_players, df_preds)
    assert rec["captain"] == "Player A"
    assert rec["vice_captain"] == "Player B"


# ==========================================
# 4. Test Report Generation Exporter
# ==========================================
def test_exporters():
    title = "IPL PDF Summary"
    data = [["Col A", "Col B"], ["Val 1", "Val 2"]]
    pdf_bytes = AdvancedExporter.generate_pdf_report(title, data)
    assert len(pdf_bytes) > 0

    slides = [{"title": "Slide 1", "content": ["Info 1", "Info 2"]}]
    pptx_bytes = AdvancedExporter.generate_pptx_report("Presentation Title", slides)
    assert len(pptx_bytes) > 0


# ==========================================
# 5. Test Advanced API Routes Integrations
# ==========================================
def test_api_routes_advanced(client):
    # Batting metrics endpoint
    res = client.get("/api/v1/analytics/batting")
    assert res.status_code == 200

    # Heatmap visual endpoint
    res_h = client.get("/api/v1/visuals/heatmap")
    assert res_h.status_code == 200

    # PDF download endpoint
    res_pdf = client.get("/api/v1/reports/download/pdf")
    assert res_pdf.status_code == 200
    assert res_pdf.headers["Content-Type"] == "application/pdf"

    # PPTX download endpoint
    res_pptx = client.get("/api/v1/reports/download/pptx")
    assert res_pptx.status_code == 200
    assert res_pptx.headers["Content-Type"] == "application/vnd.openxmlformats-officedocument.presentationml.presentation"
