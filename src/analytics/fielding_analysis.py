import plotly.graph_objects as go
import pandas as pd


class FieldingAnalyzer:
    """
    Performs analytical profiling and visualizations (Grouped Bar)
    on fielding catches, run-outs, and wicketkeeper stumpings.
    """

    @staticmethod
    def plot_fielding_actions_comparison(df_fielding: pd.DataFrame) -> go.Figure:
        """
        Plots a grouped Bar chart showing catches, run outs, and stumpings by player.
        """
        # Sum career records
        agg_df = df_fielding.groupby("player_name").agg(
            catches=("catches", "sum"),
            run_outs=("run_outs", "sum"),
            stumpings=("stumpings", "sum")
        ).reset_index()
        
        # Sort and take top 10 overall contributors
        agg_df["total_actions"] = agg_df["catches"] + agg_df["run_outs"] + agg_df["stumpings"]
        top_df = agg_df.sort_values(by="total_actions", ascending=False).head(10)
        
        fig = go.Figure()
        fig.add_trace(go.Bar(
            x=top_df["player_name"],
            y=top_df["catches"],
            name="Catches",
            marker_color='rgb(158, 202, 225)'
        ))
        fig.add_trace(go.Bar(
            x=top_df["player_name"],
            y=top_df["run_outs"],
            name="Run Outs",
            marker_color='rgb(94, 79, 162)'
        ))
        fig.add_trace(go.Bar(
            x=top_df["player_name"],
            y=top_df["stumpings"],
            name="Stumpings",
            marker_color='rgb(253, 174, 97)'
        ))
        
        fig.update_layout(
            title="Fielding Contributions Breakdown (Top 10 Players)",
            xaxis_title="Fielder Name",
            yaxis_title="Dismissals Involvements",
            barmode='group',
            xaxis_tickangle=-45
        )
        return fig

    @staticmethod
    def calculate_fielding_aggregates(df_fielding: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates simple total dismissals for testing.
        """
        df_fielding = df_fielding.copy()
        df_fielding["total_dismissals"] = df_fielding["catches"] + df_fielding["run_outs"] + df_fielding["stumpings"]
        return df_fielding
