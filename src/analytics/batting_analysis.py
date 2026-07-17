import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class BattingAnalyzer:
    """
    Performs analytical profiling and visualizations (Scatter, Bar)
    on batting strike rates, averages, boundaries, and runs contributions.
    """

    @staticmethod
    def plot_batsman_sr_vs_avg(df_batting_career: pd.DataFrame) -> go.Figure:
        """
        Generates a Scatter plot comparing player batting average (x) vs strike rate (y).
        Bubble size indicates total runs.
        """
        fig = px.scatter(
            df_batting_career,
            x="batting_average",
            y="batting_strike_rate",
            size="total_runs",
            color="total_runs",
            hover_name="player_name",
            title="Batsmen Efficiency Index: Average vs Strike Rate",
            labels={
                "batting_average": "Batting Average",
                "batting_strike_rate": "Batting Strike Rate",
                "total_runs": "Career Runs"
            },
            color_continuous_scale=px.colors.sequential.Bluered
        )
        return fig

    @staticmethod
    def calculate_boundary_contribution_rates(df_batting: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates runs scored in boundaries vs overall runs.
        """
        agg = df_batting.groupby("player_name").agg(
            total_runs=("runs_scored", "sum"),
            fours=("fours", "sum"),
            sixes=("sixes", "sum")
        ).reset_index()
        
        # Filter active players
        agg = agg[agg["total_runs"] >= 200]
        agg["boundary_runs"] = (agg["fours"] * 4) + (agg["sixes"] * 6)
        agg["boundary_pct"] = round((agg["boundary_runs"] / agg["total_runs"]) * 100, 2)
        return agg.sort_values(by="boundary_pct", ascending=False)
