import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class CaptainAnalyzer:
    """
    Performs analytical profiling and visualizations (Line/Bar charts)
    on captain win records, tenure performance, and success metrics.
    """

    @staticmethod
    def plot_captain_win_progression(
        df_captain_stats: pd.DataFrame, 
        captain_names: list
    ) -> go.Figure:
        """
        Generates a Line chart tracking captains' win percentages over seasons.
        df_captain_stats should contain columns: 'captain_name', 'season_id', 'win_percentage'.
        """
        filtered_df = df_captain_stats[df_captain_stats["captain_name"].isin(captain_names)].copy()
        # Sort values chronologically
        filtered_df.sort_values(by="season_id", inplace=True)
        
        fig = px.line(
            filtered_df,
            x="season_id",
            y="win_percentage",
            color="captain_name",
            markers=True,
            title="Captain Victory Rate Progression YoY",
            labels={"win_percentage": "Win Percentage (%)", "season_id": "Season"}
        )
        return fig

    @staticmethod
    def plot_captain_matches_handled(df_captain_stats: pd.DataFrame) -> go.Figure:
        """
        Plots a grouped Bar chart showing total matches captained vs won.
        """
        # Aggregate across seasons
        agg_df = df_captain_stats.groupby("captain_name").agg(
            matches_captained=("matches_captained", "sum"),
            matches_won=("matches_won", "sum")
        ).reset_index()
        
        agg_df = agg_df.sort_values(by="matches_captained", ascending=False).head(15)
        
        fig = go.Figure()
        fig.add_trace(go.Bar(
            x=agg_df["captain_name"],
            y=agg_df["matches_captained"],
            name="Matches Led",
            marker_color='rgb(55, 83, 109)'
        ))
        fig.add_trace(go.Bar(
            x=agg_df["captain_name"],
            y=agg_df["matches_won"],
            name="Matches Won",
            marker_color='rgb(26, 118, 141)'
        ))
        
        fig.update_layout(
            title="W/L Captain Leadership Overview (Top 15 Captains)",
            xaxis_title="Captain Player Name",
            yaxis_title="Count",
            barmode='group',
            xaxis_tickangle=-45
        )
        return fig
