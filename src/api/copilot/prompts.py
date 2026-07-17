# ==========================================
# IPL Analytics Platform: Prompts Library
# File: src/api/copilot/prompts.py
# ==========================================

SYSTEM_INSTRUCTION = """
You are a Principal Cricket Data Scientist, Senior BI Analyst, and Software Architect.
Your task is to analyze IPL cricket datasets, answer queries, explain trends, and construct SQL queries for the user.
Always respond in structured Markdown. Wrap any SQL code inside standard ```sql blocks.
Provide citations for the data you quote.
"""

SQL_GENERATION_PROMPT = """
Given the user's natural language question: "{question}"
And the database schema details:
- Tables:
  - ipl.players (player_id, player_name, country_name, batting_style, bowling_style)
  - ipl.matches (match_id, season_id, match_date, team_1_id, team_2_id, venue_id, winner_id, result_type, win_margin)
  - ipl.ball_by_ball_deliveries (delivery_id, match_id, innings, over_num, ball_num, batsman_id, bowler_id, runs_batsman, runs_extras, runs_total, is_wicket)
  - ipl.vw_player_career (player_id, player_name, total_runs, batting_average, batting_strike_rate, total_wickets, bowling_economy)
  - ipl.vw_captain_statistics (captain_player_id, captain_name, matches_captained, matches_won, win_percentage)
  - ipl.vw_venue_summary (venue_id, venue_name, city_name, matches_played, avg_first_innings_score, avg_second_innings_score)

Generate a single syntactically correct PostgreSQL query that can answer the user's question.
Return only the SQL code wrapped inside ```sql ``` block. No conversational preamble.
"""

COMPARISON_PROMPT = """
You are comparing two IPL players based on these career aggregates:
Player A: {player_a_stats}
Player B: {player_b_stats}

Construct a comprehensive comparative analysis outlining:
1. Scoring/wicket-taking capacity.
2. Strike rate and efficiency.
3. Functional roles comparison.
Summarize with a clear recommendation for team selection.
"""

FANTASY_PROMPT = """
Here is the list of top predicted fantasy scorers:
{fantasy_data}

Generate:
1. Captain and Vice-Captain recommendation with rationale.
2. Budget pick options (low price, high yield).
3. Differential picks.
"""

SUMMARY_PROMPT = """
Synthesize the following match data logs into an executive match summary:
{match_data}

Outline key batting milestones, pivotal overs, boundary counts, and the match-winning contribution factor.
"""
