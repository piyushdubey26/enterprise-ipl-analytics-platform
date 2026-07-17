from typing import Any, Dict, List, Tuple, Union
import numpy as np
import pandas as pd


class StatisticalAnalyzer:
    """
    Performs scientific statistical calculations and hypothesis testing
    on IPL cricket datasets (using Scipy and Statsmodels).
    """

    @staticmethod
    def calculate_summary_statistics(series: pd.Series) -> Dict[str, float]:
        """
        Calculates basic central tendency and dispersion stats.
        """
        series_clean = series.dropna()
        if len(series_clean) == 0:
            return {}

        return {
            "mean": float(series_clean.mean()),
            "median": float(series_clean.median()),
            "mode": float(series_clean.mode().iloc[0]) if not series_clean.mode().empty else None,
            "variance": float(series_clean.var()),
            "std_dev": float(series_clean.std()),
            "min": float(series_clean.min()),
            "max": float(series_clean.max()),
            "count": int(len(series_clean))
        }

    @staticmethod
    def calculate_confidence_interval(series: pd.Series, confidence: float = 0.95) -> Tuple[float, float]:
        """
        Calculates the confidence interval for the mean of a series using normal distribution.
        """
        import scipy.stats as st
        series_clean = series.dropna()
        n = len(series_clean)
        if n < 2:
            return (float('nan'), float('nan'))
        
        mean = series_clean.mean()
        sem = st.sem(series_clean) # Standard error of mean
        
        interval = st.t.interval(confidence, df=n-1, loc=mean, scale=sem)
        return float(interval[0]), float(interval[1])

    @staticmethod
    def perform_t_test(series_a: pd.Series, series_b: pd.Series) -> Dict[str, Any]:
        """
        Performs a two-sample independent T-Test to compare means.
        E.g. compare runs of two players.
        """
        import scipy.stats as st
        sa = series_a.dropna()
        sb = series_b.dropna()
        
        t_stat, p_val = st.ttest_ind(sa, sb, equal_var=False)
        return {
            "t_statistic": float(t_stat),
            "p_value": float(p_val),
            "significant": bool(p_val < 0.05),
            "mean_a": float(sa.mean()) if len(sa) > 0 else 0.00,
            "mean_b": float(sb.mean()) if len(sb) > 0 else 0.00
        }

    @staticmethod
    def perform_chi_square_test(df: pd.DataFrame, col1: str, col2: str) -> Dict[str, Any]:
        """
        Performs a Chi-Square test of independence between two categorical columns.
        E.g. toss decision vs city.
        """
        import scipy.stats as st
        contingency_table = pd.crosstab(df[col1], df[col2])
        chi2, p_val, dof, expected = st.chi2_contingency(contingency_table)
        
        return {
            "chi2_statistic": float(chi2),
            "p_value": float(p_val),
            "dof": int(dof),
            "significant": bool(p_val < 0.05)
        }

    @staticmethod
    def perform_anova(groups: List[pd.Series]) -> Dict[str, Any]:
        """
        Performs a one-way ANOVA test to compare means across 3+ groups.
        E.g. runs scored across different batting positions.
        """
        import scipy.stats as st
        cleaned_groups = [g.dropna() for g in groups if len(g.dropna()) > 0]
        if len(cleaned_groups) < 2:
            return {"f_statistic": float('nan'), "p_value": float('nan'), "significant": False}

        f_stat, p_val = st.f_oneway(*cleaned_groups)
        return {
            "f_statistic": float(f_stat),
            "p_value": float(p_val),
            "significant": bool(p_val < 0.05)
        }

    @staticmethod
    def perform_linear_regression(df: pd.DataFrame, x_col: str, y_col: str) -> Dict[str, Any]:
        """
        Performs simple linear regression.
        E.g. predict match score based on wickets lost.
        """
        import statsmodels.api as sm
        df_clean = df[[x_col, y_col]].dropna()
        if len(df_clean) < 3:
            return {}

        X = sm.add_constant(df_clean[x_col])
        y = df_clean[y_col]
        
        model = sm.OLS(y, X).fit()
        return {
            "r_squared": float(model.rsquared),
            "intercept": float(model.params.iloc[0]),
            "coefficient": float(model.params.iloc[1]),
            "p_value_coefficient": float(model.pvalues.iloc[1]),
            "significant": bool(model.pvalues.iloc[1] < 0.05)
        }
