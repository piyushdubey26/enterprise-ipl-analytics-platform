import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class PartnershipAnalyzer:
    """
    Performs analytical profiling and visualizations (Bubble charts)
    on batting partnership stands and runner dynamics.
    """

    @staticmethod
    def plot_partnership_bubble_chart(df_partnerships_with_balls: pd.DataFrame) -> go.Figure:
        """
        Plots a Bubble chart showing partnership runs (x) vs balls faced (y).
        Bubble size indicates the partnership run rate.
        df_partnerships_with_balls should contain: 'player_pair', 'runs_total', 'balls_faced', 'run_rate'.
        """
        fig = px.scatter(
            df_partnerships_with_balls,
            x="runs_total",
            y="balls_faced",
            size="run_rate",
            color="run_rate",
            hover_name="player_pair",
            title="Partnership Scoring Index (Runs vs Balls vs Run Rate)",
            labels={
                "runs_total": "Partnership Runs",
                "balls_faced": "Balls Faced",
                "run_rate": "Run Rate (Runs/Over)"
            },
            color_continuous_scale=px.colors.sequential.Plasma
        )
        return fig

    @staticmethod
    def calculate_partnership_contribution_ratios(
        df_partnerships: pd.DataFrame, 
        batsman_col: str = "batsman_1"
    ) -> pd.DataFrame:
        """
        Calculates the ratio of runs contributed by batsman 1 vs batsman 2 in partnerships.
        """
        df_valid = df_partnerships.dropna(subset=["runs_batsman_1", "runs_batsman_2", "runs_total"]).copy()
        
        # Prevent division by zero
        df_valid = df_valid[df_valid["runs_total"] > 0]
        
        df_valid["b1_contribution_pct"] = round((df_valid["runs_batsman_1"] / df_valid["runs_total"]) * 100, 2)
        df_valid["b2_contribution_pct"] = round((df_valid["runs_batsman_2"] / df_valid["runs_total"]) * 100, 2)
        
        return df_valid[[
            "match_id", "innings", batsman_col, "batsman_2", 
            "runs_total", "b1_contribution_pct", "b2_contribution_pct"
        ]].sort_values(by="runs_total", ascending=False)

    @staticmethod
    def filter_century_partnerships(df_partnerships: pd.DataFrame) -> pd.DataFrame:
        """
        Vectorized filter for century partnerships (>= 100 runs).
        """
        return df_partnerships[df_partnerships["runs_total"] >= 100].sort_values(by="runs_total", ascending=False)
