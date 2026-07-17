import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class TeamAnalyzer:
    """
    Performs analytical profiling and visualizations (Treemaps, Sunbursts)
    on team standings, head-to-heads, and seasonal win stats.
    """

    @staticmethod
    def plot_team_wins_treemap(df_matches: pd.DataFrame) -> go.Figure:
        """
        Plots a Plotly Treemap of wins categorized by season and team.
        """
        # Group by season and winner
        win_counts = df_matches.groupby(["season", "winner"]).size().reset_index(name="wins_count")
        fig = px.treemap(
            win_counts,
            path=["season", "winner"],
            values="wins_count",
            title="Seasonal Franchise Victory Breakdown (Treemap)"
        )
        return fig

    @staticmethod
    def plot_team_wins_sunburst(df_matches: pd.DataFrame) -> go.Figure:
        """
        Plots a Plotly Sunburst of team wins categorizing by season, winner, and city.
        """
        win_counts = df_matches.groupby(["season", "winner", "city"]).size().reset_index(name="wins_count")
        fig = px.sunburst(
            win_counts,
            path=["season", "winner", "city"],
            values="wins_count",
            title="Seasonal Wins by Franchise & Match Venue City (Sunburst)"
        )
        return fig

    @staticmethod
    def calculate_head_to_head_matrix(df_matches: pd.DataFrame) -> pd.DataFrame:
        """
        Generates a cross-tabulated matrix showing total match wins between all franchises.
        """
        df_valid = df_matches[df_matches["winner"].notna()].copy()
        # Crosstab winner against team_1 and team_2 to map matches outcomes
        # Since team_1 and team_2 are interchangeable, we aggregate results
        m1 = pd.crosstab(df_valid["winner"], df_valid["team_1"])
        m2 = pd.crosstab(df_valid["winner"], df_valid["team_2"])
        
        # Combine
        matrix = m1.add(m2, fill_value=0).astype(int)
        return matrix
