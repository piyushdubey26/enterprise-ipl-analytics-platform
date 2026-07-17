import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class FantasyAnalyzer:
    """
    Performs analytical profiling and visualizations (Boxplots, Scatter)
    on player fantasy points, auction price ROI, and ratings.
    """

    @staticmethod
    def plot_fantasy_points_by_role(df_fantasy_with_role: pd.DataFrame) -> go.Figure:
        """
        Plots a Boxplot showing the distribution of fantasy points scored per role.
        df_fantasy_with_role must contain columns: 'role_name', 'points'.
        """
        fig = px.box(
            df_fantasy_with_role,
            x="role_name",
            y="points",
            color="role_name",
            title="Fantasy Points Yield Distribution by Player Role Group",
            labels={"points": "Fantasy Points Scored", "role_name": "Player Role"}
        )
        return fig

    @staticmethod
    def calculate_auction_roi_percentile(
        df_fantasy: pd.DataFrame, 
        df_auction: pd.DataFrame
    ) -> pd.DataFrame:
        """
        Combines seasonal fantasy points and auction price, and calculates
        the ROI metric (Points per Crore) and its percentile rank.
        """
        # Group fantasy by season and player
        f_agg = df_fantasy.groupby(["season_id", "player_name"])["points"].sum().reset_index()
        
        # Merge with auction price
        merged = pd.merge(
            f_agg, 
            df_auction, 
            on=["season_id", "player_name"], 
            how="inner"
        )
        
        # Filter sold players with positive pricing
        merged = merged[merged["price_in_crores"] > 0.0].copy()
        
        # ROI
        merged["points_per_crore"] = round(merged["points"] / merged["price_in_crores"], 2)
        
        # Percentile rank (higher is better ROI)
        merged["roi_percentile"] = round(
            merged.groupby("season_id")["points_per_crore"].rank(pct=True) * 100, 2
        )
        return merged.sort_values(by="roi_percentile", ascending=False)
