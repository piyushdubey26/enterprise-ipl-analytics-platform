from typing import Any, Dict, List, Tuple
import numpy as np
import pandas as pd


class EDAProfiler:
    """
    Performs Exploratory Data Analysis profiling on pandas DataFrames,
    including missing values, duplicates, skewness, kurtosis, and outlier bounds.
    """

    @staticmethod
    def profile_missing_values(df: pd.DataFrame) -> pd.DataFrame:
        """
        Profiles missing values in a DataFrame.
        Returns a DataFrame showing total count and percentage of missing values.
        """
        missing_count = df.isnull().sum()
        missing_percent = (missing_count / len(df)) * 100
        profile = pd.DataFrame({
            "missing_count": missing_count,
            "missing_percentage": round(missing_percent, 2)
        })
        return profile[profile["missing_count"] > 0].sort_values(by="missing_count", ascending=False)

    @staticmethod
    def profile_duplicates(df: pd.DataFrame, subset: List[str] = None) -> Dict[str, Any]:
        """
        Identifies duplicate rows globally or based on a subset of key columns.
        """
        duplicate_mask = df.duplicated(subset=subset, keep=False)
        duplicate_count = duplicate_mask.sum()
        return {
            "duplicate_count": int(duplicate_count),
            "duplicate_percentage": round((duplicate_count / len(df)) * 100, 2) if len(df) > 0 else 0.0,
            "has_duplicates": bool(duplicate_count > 0)
        }

    @staticmethod
    def profile_distributions(df: pd.DataFrame) -> pd.DataFrame:
        """
        Calculates skewness and kurtosis for numeric columns.
        """
        numeric_cols = df.select_dtypes(include=[np.number]).columns
        if len(numeric_cols) == 0:
            return pd.DataFrame()

        skewness = df[numeric_cols].skew()
        kurtosis = df[numeric_cols].kurt()
        
        return pd.DataFrame({
            "skewness": round(skewness, 4),
            "kurtosis": round(kurtosis, 4)
        })

    @staticmethod
    def detect_outliers_iqr(df: pd.DataFrame, column: str, k: float = 1.5) -> Tuple[pd.Series, Dict[str, float]]:
        """
        Detects outliers in a specific column using the Interquartile Range (IQR) method.
        
        Args:
            df: The pandas DataFrame.
            column: Name of the column.
            k: Scale factor, defaults to 1.5.
            
        Returns:
            Tuple[pd.Series, Dict[str, float]]: (Boolean mask of outliers, Dict of Q1, Q3, IQR, bounds)
        """
        if column not in df.columns:
            raise ValueError(f"Column '{column}' does not exist in the DataFrame.")

        series = df[column].dropna()
        if len(series) == 0:
            return pd.Series(False, index=df.index), {}

        q1 = series.quantile(0.25)
        q3 = series.quantile(0.75)
        iqr = q3 - q1
        
        lower_bound = q1 - (k * iqr)
        upper_bound = q3 + (k * iqr)
        
        outlier_mask = (df[column] < lower_bound) | (df[column] > upper_bound)
        
        metrics = {
            "q1": float(q1),
            "q3": float(q3),
            "iqr": float(iqr),
            "lower_bound": float(lower_bound),
            "upper_bound": float(upper_bound)
        }
        
        return outlier_mask, metrics

    @staticmethod
    def correlation_matrix(df: pd.DataFrame, method: str = "pearson") -> pd.DataFrame:
        """
        Computes the correlation matrix for all numeric columns.
        """
        numeric_df = df.select_dtypes(include=[np.number])
        if numeric_df.empty:
            return pd.DataFrame()
        return numeric_df.corr(method=method)
