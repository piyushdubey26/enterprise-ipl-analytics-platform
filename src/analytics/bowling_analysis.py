import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class BowlingAnalyzer:
    """
    Performs analytical profiling and visualizations (Scatter, Bar)
    on bowler economy rates, strike rates, wickets, and maiden overs.
    """

    @staticmethod
    def plot_bowler_econ_vs_wickets(df_bowling_career: pd.DataFrame) -> go.Figure:
        """
        Generates a Scatter plot comparing bowler economy (x) vs total wickets (y).
        Bubble size represents career balls bowled.
        """
        fig = px.scatter(
            df_bowling_career,
            x="bowling_economy",
            y="total_wickets",
            size="total_balls_bowled",
            color="total_wickets",
            hover_name="player_name",
            title="Bowlers Performance Grid: Economy vs Wickets",
            labels={
                "bowling_economy": "Bowling Economy (Runs/Over)",
                "total_wickets": "Total Wickets",
                "total_balls_bowled": "Balls Bowled"
            },
            color_continuous_scale=px.colors.sequential.Viridis
        )
        return fig

    @staticmethod
    def calculate_bowler_efficiency_metrics(df_bowling: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates bowling averages and balls per wicket.
        """
        agg = df_bowling.groupby("player_name").agg(
            wickets=("wickets_taken", "sum"),
            runs_conceded=("runs_conceded", "sum"),
            overs_bowled=("overs_bowled", "sum")
        ).reset_index()
        
        # Filter active bowlers
        agg = agg[agg["wickets"] >= 15]
        
        # Convert overs (e.g. 30.2 overs to balls)
        # Note: simplistic estimation
        agg["balls"] = agg["overs_bowled"].astype(float) * 6
        agg["bowling_average"] = round(agg["runs_conceded"] / agg["wickets"], 2)
        agg["bowling_strike_rate"] = round(agg["balls"] / agg["wickets"], 2)
        
        return agg.sort_values(by="bowling_average", ascending=True)
