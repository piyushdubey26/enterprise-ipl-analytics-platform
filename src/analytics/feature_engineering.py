from typing import List, Union
import numpy as np
import pandas as pd


class FeatureEngineer:
    """
    Constructs high-performance analytics indices and features
    from raw/processed dataframes, optimizing for ML and dashboards.
    """

    @staticmethod
    def calculate_form_index(series: pd.Series, span: int = 5) -> pd.Series:
        """
        Calculates an exponential rolling average of recent performance (runs or fantasy points).
        More recent matches carry exponentially higher weights.
        """
        return series.ewm(span=span, adjust=False).mean()

    @staticmethod
    def calculate_consistency_score(series: pd.Series) -> float:
        """
        Consistency score based on Inverse Coefficient of Variation.
        Higher score indicates high run scoring stability.
        """
        mean = series.mean()
        std = series.std()
        if pd.isna(mean) or mean == 0 or pd.isna(std) or std == 0:
            return 0.0
        return float(mean / std)

    @staticmethod
    def calculate_venue_difficulty_index(df_deliveries: pd.DataFrame, venue_col: str = "venue") -> pd.Series:
        """
        Calculates venue difficulty. Values range from 0 (very easy batting pitch) to 1 (highly difficult pitch).
        Formula: 1 - (avg_runs_at_venue / max_avg_runs_across_venues)
        """
        venue_avg = df_deliveries.groupby(venue_col)["runs_total"].mean()
        max_avg = venue_avg.max()
        if max_avg == 0:
            return pd.Series(0.0, index=venue_avg.index)
        return 1.0 - (venue_avg / max_avg)

    @staticmethod
    def calculate_win_probability_features(
        match_id: int,
        innings: int,
        over_num: int,
        ball_num: int,
        runs_scored: int,
        wickets_lost: int,
        target: int = None
    ) -> dict:
        """
        Computes real-time win probability parameters for in-play models.
        
        Args:
            match_id: Match ID.
            innings: Innings (1 or 2).
            over_num: Completed overs (0-19).
            ball_num: Completed balls in current over (1-6).
            runs_scored: Running total score.
            wickets_lost: Running total wickets fallen (0-10).
            target: Innings 1 score + 1 (only required for Innings 2).
            
        Returns:
            dict: Calculated parameters like required run rate, wickets remaining, etc.
        """
        balls_bowled = (over_num * 6) + ball_num
        balls_remaining = 120 - balls_bowled
        wickets_remaining = 10 - wickets_lost
        
        current_rr = (runs_scored / (balls_bowled / 6.0)) if balls_bowled > 0 else 0.00
        
        req_rr = 0.00
        runs_required = 0
        
        if innings == 2 and target is not None:
            runs_required = max(0, target - runs_scored)
            if balls_remaining > 0:
                req_rr = (runs_required / (balls_remaining / 6.0))
            else:
                req_rr = 99.99 if runs_required > 0 else 0.00

        return {
            "match_id": match_id,
            "innings": innings,
            "balls_remaining": int(balls_remaining),
            "wickets_remaining": int(wickets_remaining),
            "current_run_rate": round(float(current_rr), 2),
            "runs_required": int(runs_required),
            "required_run_rate": round(float(req_rr), 2)
        }

    @staticmethod
    def calculate_momentum_index(win_loss_series: pd.Series, window: int = 3) -> pd.Series:
        """
        Momentum index: rolling win ratio for a team.
        1 indicates all wins in window, 0 indicates all losses.
        """
        # win_loss_series should contain 1 for win, 0 for loss/no result
        return win_loss_series.rolling(window=window, min_periods=1).mean()
