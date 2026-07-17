import plotly.express as px
import plotly.graph_objects as go
import pandas as pd


class MatchAnalyzer:
    """
    Performs analytical profiling and visualizations (Histograms, Heatmaps)
    on match victory margins and run-scoring outcomes.
    """

    @staticmethod
    def plot_victory_margins_distribution(df_matches: pd.DataFrame) -> go.Figure:
        """
        Plots a Plotly Histogram showing the distribution of victory margins (runs vs wickets).
        """
        df_runs = df_matches[df_matches["result_type"] == "runs"].copy()
        df_wickets = df_matches[df_matches["result_type"] == "wickets"].copy()
        
        fig = go.Figure()
        
        # Runs Margin Histogram
        fig.add_trace(go.Histogram(
            x=df_runs["win_margin"],
            name="Win by Runs (Runs)",
            xbins=dict(start=0, end=150, size=10),
            marker_color='#FF6666',
            opacity=0.75
        ))
        
        # Wickets Margin Histogram
        fig.add_trace(go.Histogram(
            x=df_wickets["win_margin"],
            name="Win by Wickets (Wickets)",
            xbins=dict(start=1, end=10, size=1),
            marker_color='#66B2FF',
            opacity=0.75,
            visible=False # Hidden initially, toggled via dropdown
        ))
        
        # Dropdown menus for switching between margins
        fig.update_layout(
            updatemenus=[
                dict(
                    type="buttons",
                    direction="right",
                    active=0,
                    x=0.5,
                    y=1.15,
                    xanchor="center",
                    buttons=list([
                        dict(
                            label="Runs Margin",
                            method="update",
                            args=[{"visible": [True, False]},
                                  {"title": "Victory Run Margins Distribution",
                                   "xaxis": {"title": "Win Margin (Runs)"}}]
                        ),
                        dict(
                            label="Wickets Margin",
                            method="update",
                            args=[{"visible": [False, True]},
                                  {"title": "Victory Wicket Margins Distribution",
                                   "xaxis": {"title": "Win Margin (Wickets)"}}]
                        )
                    ])
                )
            ],
            title="Match Victory Margins Distribution Profile",
            xaxis_title="Win Margin (Runs)",
            yaxis_title="Match Count",
            barmode='overlay'
        )
        return fig

    @staticmethod
    def plot_run_rate_wickets_heatmap(df_deliveries_grouped: pd.DataFrame) -> go.Figure:
        """
        Generates a Plotly Heatmap correlating run rates and wickets fallen.
        df_deliveries_grouped must contain columns: 'over_num', 'avg_runs', 'wickets_count'.
        """
        pivot_table = df_deliveries_grouped.pivot_table(
            index="over_num",
            columns="wickets_count",
            values="avg_runs",
            fill_value=0.0
        )
        
        fig = px.imshow(
            pivot_table,
            labels=dict(x="Wickets Fallen", y="Over Number", color="Average Runs"),
            x=pivot_table.columns,
            y=pivot_table.index,
            title="Correlation Heatmap: Over Number vs Wickets vs Runs Scored",
            color_continuous_scale="Viridis"
        )
        return fig
