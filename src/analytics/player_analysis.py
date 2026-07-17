import plotly.graph_objects as go
import pandas as pd
from typing import List


class PlayerAnalyzer:
    """
    Performs analytical profiling and Plotly visualizations
    on player stats and performance metrics.
    """

    @staticmethod
    def get_player_radar_chart(
        df_player_career: pd.DataFrame, 
        player_names: List[str]
    ) -> go.Figure:
        """
        Generates a Plotly radar chart comparing batting/bowling/fielding dimensions
        across selected players.
        """
        fig = go.Figure()
        
        # Max scaling values for metrics normalization
        metrics = ["matches_played", "total_runs", "batting_average", "total_wickets", "catches_taken"]
        max_vals = {m: df_player_career[m].max() for m in metrics}
        
        for name in player_names:
            player_row = df_player_career[df_player_career["player_name"] == name]
            if player_row.empty:
                continue
                
            # Normalized values for radar representation (0 to 1)
            values = []
            for m in metrics:
                val = player_row[m].values[0]
                max_val = max_vals[m]
                values.append((val / max_val) if max_val > 0 else 0)
                
            fig.add_trace(go.Scatterpolar(
                r=values + [values[0]],
                theta=metrics + [metrics[0]],
                fill='toself',
                name=name
            ))
            
        fig.update_layout(
            polar=dict(radialaxis=dict(visible=True, range=[0, 1])),
            showlegend=True,
            title="Multi-dimensional Player Profile Comparison"
        )
        return fig

    @staticmethod
    def plot_player_runs_distribution(
        df_batting: pd.DataFrame, 
        player_names: List[str]
    ) -> go.Figure:
        """
        Generates a Plotly Boxplot showing the runs distribution (consistency) for selected players.
        """
        fig = go.Figure()
        for name in player_names:
            player_df = df_batting[df_batting["player_name"] == name]
            fig.add_trace(go.Box(
                y=player_df["runs_scored"],
                name=name,
                boxpoints='all',
                jitter=0.3,
                whiskerwidth=0.2
            ))
        fig.update_layout(
            title="Innings Runs Distribution & Consistency Comparison",
            yaxis_title="Runs Scored per Match"
        )
        return fig

    @staticmethod
    def calculate_player_career_averages(df_batting: pd.DataFrame) -> pd.DataFrame:
        """
        Vectorized helper to aggregate standard career runs and count.
        """
        return df_batting.groupby("player_name").agg(
            matches_played=("match_id", "count"),
            total_runs=("runs_scored", "sum"),
            avg_runs=("runs_scored", "mean")
        ).reset_index()
