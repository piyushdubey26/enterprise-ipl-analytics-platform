from typing import Any, Dict
import pandas as pd

from src.utils.logging import logger


class DataQualityAssurer:
    """
    Performs data quality checks, outlier detection, duplicate reporting,
    and returns a structured data quality report.
    """

    def generate_missing_value_report(self, df: pd.DataFrame, name: str) -> Dict[str, float]:
        """
        Calculates percentage of missing values per column.
        """
        total_rows = len(df)
        if total_rows == 0:
            return {}

        report = {}
        for col in df.columns:
            null_count = df[col].isnull().sum()
            pct_missing = (null_count / total_rows) * 100
            if pct_missing > 0:
                report[col] = round(pct_missing, 2)
        
        logger.debug(f"Data Quality: Missing values report for '{name}': {report}")
        return report

    def detect_outliers_matches(self, df: pd.DataFrame) -> Dict[str, int]:
        """
        Identifies logical outliers in matches records (e.g. negative win margin or excessive margin).
        """
        outliers = {}
        
        # Check column existence first
        win_by_runs_col = "win_by_runs" if "win_by_runs" in df.columns else ("win_margin" if "win_margin" in df.columns else None)
        win_by_wickets_col = "win_by_wickets" if "win_by_wickets" in df.columns else None
        
        if win_by_runs_col:
            neg_runs = df[df[win_by_runs_col] < 0]
            if not neg_runs.empty:
                outliers["negative_win_by_runs_matches"] = len(neg_runs)
            
            excessive_runs = df[df[win_by_runs_col] > 200]
            if not excessive_runs.empty:
                outliers["anomalous_large_runs_margin_matches"] = len(excessive_runs)
                
        if win_by_wickets_col:
            neg_wickets = df[df[win_by_wickets_col] < 0]
            if not neg_wickets.empty:
                outliers["negative_win_by_wickets_matches"] = len(neg_wickets)
                
            excessive_wickets = df[df[win_by_wickets_col] > 10]
            if not excessive_wickets.empty:
                outliers["anomalous_large_wickets_margin_matches"] = len(excessive_wickets)

        return outliers

    def detect_outliers_deliveries(self, df: pd.DataFrame) -> Dict[str, int]:
        """
        Identifies logical outliers in delivery logs (e.g. ball score > 8 runs, or negative runs).
        """
        outliers = {}

        # Negative runs
        if "total_runs" in df.columns:
            neg_total = df[df["total_runs"] < 0]
            if not neg_total.empty:
                outliers["negative_runs_deliveries"] = len(neg_total)

            # Anomalously large runs off single delivery
            anomalous_runs = df[df["total_runs"] > 10]
            if not anomalous_runs.empty:
                outliers["excessive_single_ball_runs_deliveries"] = len(anomalous_runs)

        # Over range check
        if "over" in df.columns:
            is_super_over = df["is_super_over"] if "is_super_over" in df.columns else pd.Series(False, index=df.index)
            # Ensure is_super_over is a Series of boolean values
            if not isinstance(is_super_over, pd.Series):
                is_super_over = pd.Series(is_super_over, index=df.index).fillna(False).astype(bool)
            
            invalid_overs = df[(df["over"] > 19) & (~is_super_over)]
            if not invalid_overs.empty:
                outliers["invalid_over_numbers"] = len(invalid_overs)

        return outliers

    def verify_quality(self, matches_df: pd.DataFrame, deliveries_df: pd.DataFrame) -> Dict[str, Any]:
        """
        Compiles the full Data Quality assessment report.
        """
        logger.info("Executing automated data quality verification checks...")
        
        matches_duplicates = matches_df.duplicated(subset=["match_id"]).sum() if "match_id" in matches_df.columns else 0
        
        report = {
            "summary": {
                "matches_row_count": len(matches_df),
                "deliveries_row_count": len(deliveries_df),
                "matches_duplicates_count": int(matches_duplicates)
            },
            "missing_values": {
                "matches": self.generate_missing_value_report(matches_df, "matches"),
                "deliveries": self.generate_missing_value_report(deliveries_df, "deliveries")
            },
            "outliers": {
                "matches": self.detect_outliers_matches(matches_df),
                "deliveries": self.detect_outliers_deliveries(deliveries_df)
            },
            "status": "PASS"
        }

        # If we have negative runs or negative margins, flag status as WARNING
        if (report["outliers"]["matches"].get("negative_win_by_runs_matches", 0) > 0 or 
            report["outliers"]["deliveries"].get("negative_runs_deliveries", 0) > 0 or
            matches_duplicates > 0):
            report["status"] = "WARNING"
            logger.warning(f"Data Quality checks completed with warnings. Report: {report['outliers']}")
        else:
            logger.info("Data Quality checks completed with status PASS.")

        return report
