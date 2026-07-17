import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class SeasonAnalyzer:
    """
    Performs seasonal aggregation analysis and animated bubble/scatter
    visualizations tracking metrics and trends YoY.
    """

    @staticmethod
    def plot_season_runs_wickets_trend(df_season_summary: pd.DataFrame) -> go.Figure:
        """
        Plots a dual-axis Line chart showing total runs scored and wickets taken YoY.
        """
        # Sort chronologically
        df_sorted = df_season_summary.sort_values(by="season_id")
        
        fig = go.Figure()
        
        # Runs Line (Primary Y-axis)
        fig.add_trace(go.Scatter(
            x=df_sorted["season_id"],
            y=df_sorted["total_runs_scored"],
            name="Total Runs Scored",
            mode='lines+markers',
            line=dict(color='firebrick', width=3)
        ))
        
        # Wickets Line (Secondary Y-axis)
        fig.add_trace(go.Scatter(
            x=df_sorted["season_id"],
            y=df_sorted["total_wickets_taken"],
            name="Total Wickets Taken",
            mode='lines+markers',
            line=dict(color='royalblue', width=3),
            yaxis="y2"
        ))
        
        # Configure layout for dual y-axis
        fig.update_layout(
            title="IPL Seasonal Run-Scoring & Wicket-Taking Trends YoY",
            xaxis_title="Season Year",
            yaxis=dict(
                title="Total Runs Scored",
                titlefont=dict(color="firebrick"),
                tickfont=dict(color="firebrick")
            ),
            yaxis2=dict(
                title="Total Wickets Taken",
                titlefont=dict(color="royalblue"),
                tickfont=dict(color="royalblue"),
                anchor="x",
                overlaying="y",
                side="right"
            ),
            showlegend=True
        )
        return fig

    @staticmethod
    def plot_team_points_progression_animated(df_team_season_stats: pd.DataFrame) -> go.Figure:
        """
        Generates an animated Plotly Scatter/Bubble chart tracking team standing points.
        The animation steps through seasons, showing points on the x-axis and wins on the y-axis.
        """
        df_sorted = df_team_season_stats.sort_values(by="season_id").copy()
        # Ensure season_id is treated as integer or string category for ordering
        df_sorted["season"] = df_sorted["season_id"].astype(str)
        
        fig = px.scatter(
            df_sorted,
            x="points",
            y="matches_won",
            animation_frame="season",
            animation_group="team_name",
            size="win_percentage",
            color="team_name",
            hover_name="team_name",
            range_x=[0, 30],
            range_y=[0, 20],
            title="Animated Franchise Standings & Points Progression",
            labels={"points": "Standing Points", "matches_won": "Matches Won"}
        )
        # Slow down the animation speed slightly for better UX
        fig.layout.updatemenus[0].buttons[0].args[1]["frame"]["duration"] = 1000
        return fig
