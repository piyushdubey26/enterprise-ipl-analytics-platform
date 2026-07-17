import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class VenueAnalyzer:
    """
    Performs analytical profiling and visualizations (Violin/Boxplots)
    on match scores and team outcomes at different stadiums.
    """

    @staticmethod
    def plot_venue_score_distribution(df_deliveries_grouped: pd.DataFrame) -> go.Figure:
        """
        Generates a Plotly Violin plot of match scores across venues.
        df_deliveries_grouped must contain columns: 'match_id', 'venue', 'innings_score'.
        """
        fig = px.violin(
            df_deliveries_grouped,
            x="venue",
            y="innings_score",
            box=True,
            points="all",
            title="Innings Score Distribution by Match Venue Stadium",
            labels={"innings_score": "Total Runs per Innings"}
        )
        fig.update_layout(xaxis_tickangle=-45)
        return fig

    @staticmethod
    def plot_toss_decision_wins_by_venue(df_matches: pd.DataFrame) -> go.Figure:
        """
        Plots a grouped Bar chart showing success of toss decisions (bat vs field) per venue.
        """
        # Determine if toss winner also won match
        df_valid = df_matches[df_matches["winner"].notna() & df_matches["toss_decision"].notna()].copy()
        df_valid["toss_match_win"] = df_valid["toss_winner"] == df_valid["winner"]
        
        # Group
        grouped = df_valid.groupby(["venue", "toss_decision"])["toss_match_win"].mean().reset_index()
        grouped["success_pct"] = round(grouped["toss_match_win"] * 100, 2)
        
        fig = px.bar(
            grouped,
            x="venue",
            y="success_pct",
            color="toss_decision",
            barmode="group",
            title="Match Win Success Rate of Toss Winner by Decision & Venue",
            labels={"success_pct": "Win Probability (%)", "toss_decision": "Toss Selection"}
        )
        fig.update_layout(xaxis_tickangle=-45)
        return fig

    @staticmethod
    def calculate_venue_chase_ratios(df_matches: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates the ratio of matches won by team batting second (chasing) vs team batting first by venue.
        """
        df_valid = df_matches[df_matches["winner"].notna() & (df_matches["result"].isin(["runs", "wickets"]))].copy()
        
        # Determine chase win: if winner is team 2 (since team 2 always bats 2nd in standard historical raw data)
        # Note: in Kaggle matches.csv, "win_by_wickets" > 0 or result = 'wickets' means chase win
        df_valid["chase_win"] = df_valid["win_by_wickets"] > 0
        
        ratios = df_valid.groupby("venue").agg(
            total_matches=("match_id", "count"),
            chase_wins=("chase_win", "sum")
        ).reset_index()
        ratios["chase_win_pct"] = round((ratios["chase_wins"] / ratios["total_matches"]) * 100, 2)
        return ratios.sort_values(by="chase_win_pct", ascending=False)
