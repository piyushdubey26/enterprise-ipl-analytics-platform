-- ============================================================================
-- IPL Analytics Platform: Death Over Analytics
-- File: database/analytics/11_death_over_analytics.sql
-- ============================================================================

-- Query 1: Death Over Scoring Rate YoY (Overs 15-19 runs)
-- Business Use Case: Measure if closing hitters have become more dominant over seasons.
-- Optimization: Index on ball_by_ball_deliveries(over_num).
SELECT 
    m.season_id,
    SUM(bd.runs_total) AS death_runs,
    COUNT(bd.delivery_id) AS death_balls,
    ROUND((SUM(bd.runs_total)::DECIMAL / COUNT(bd.delivery_id)) * 6.0, 2) AS death_run_rate
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY m.season_id
ORDER BY m.season_id DESC;


-- Query 2: Best Death Over Hits (Strike Rate, Minimum 100 balls)
-- Business Use Case: Find closing batsmen who score rapidly under high-stress match phases.
SELECT 
    bd.batsman_id,
    p.player_name,
    SUM(bd.runs_batsman) AS runs,
    COUNT(bd.delivery_id) AS balls_faced,
    ROUND((SUM(bd.runs_batsman)::DECIMAL / NULLIF(COUNT(bd.delivery_id), 0)) * 100, 2) AS strike_rate,
    SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END) AS sixes
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.batsman_id = p.player_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY bd.batsman_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 100
ORDER BY strike_rate DESC
LIMIT 10;


-- Query 3: Best Death Over Bowlers (Economy Rate, Minimum 100 balls)
-- Business Use Case: Highlight bowlers who restrict run flows in late overs.
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(bd.delivery_id) / 6 AS overs_bowled,
    SUM(bd.runs_total) AS runs_conceded,
    ROUND(SUM(bd.runs_total) / (COUNT(bd.delivery_id) / 6.0), 2) AS economy_rate
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY bd.bowler_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 100
ORDER BY economy_rate ASC
LIMIT 10;


-- Query 4: Most Wickets in Death Overs (Bowlers)
-- Business Use Case: Identify late-innings strike bowlers.
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(CASE WHEN bd.is_wicket = TRUE AND bd.dismissal_kind NOT IN ('run out', 'retired hurt') THEN 1 END) AS death_wickets
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY bd.bowler_id, p.player_name
ORDER BY death_wickets DESC
LIMIT 10;


-- Query 5: Team Death Over Dominance (Average runs scored vs runs conceded)
-- Business Use Case: Evaluate which teams have the best finishing utility in both departments.
WITH team_death_scored AS (
    SELECT 
        m.season_id,
        pms.team_id,
        AVG(ds.runs) AS avg_scored,
        AVG(ds.wickets) AS avg_wickets_lost
    FROM ipl.death_over_summary ds
    JOIN ipl.matches m ON ds.match_id = m.match_id
    JOIN ipl.player_match_statistics pms ON ds.match_id = pms.match_id
    GROUP BY m.season_id, pms.team_id
)
SELECT 
    t.team_name,
    tds.season_id,
    ROUND(tds.avg_scored, 2) AS average_death_runs_scored,
    ROUND(tds.avg_wickets_lost, 2) AS average_wickets_lost
FROM team_death_scored tds
JOIN ipl.teams t ON tds.team_id = t.team_id
ORDER BY tds.season_id DESC, average_death_runs_scored DESC;


-- Query 6: Late Innings scoring impact (>= 60 runs) vs Wins
-- Business Use Case: Test correlation of explosive finishes on matches wins.
WITH ds_score_wins AS (
    SELECT 
        ds.match_id,
        m.winner_id,
        CASE WHEN ds.innings = 1 THEN m.team_1_id ELSE m.team_2_id END AS batting_team_id,
        ds.runs
    FROM ipl.death_over_summary ds
    JOIN ipl.matches m ON ds.match_id = m.match_id
)
SELECT 
    CASE WHEN runs >= 60 THEN 'High Scoring Finish (>=60)' ELSE 'Low/Normal Finish (<60)' END AS finish_category,
    COUNT(match_id) AS total_cases,
    SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END) AS wins,
    ROUND(
        (SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(match_id)) * 100, 2
    ) AS win_rate_pct
FROM ds_score_wins
GROUP BY 1;


-- Query 7: Death Over Wickets Lost vs Win Rate Correlation
-- Business Use Case: Verify if late collapses prevent team victories.
WITH ds_wicket_wins AS (
    SELECT 
        ds.match_id,
        m.winner_id,
        CASE WHEN ds.innings = 1 THEN m.team_1_id ELSE m.team_2_id END AS batting_team_id,
        ds.wickets
    FROM ipl.death_over_summary ds
    JOIN ipl.matches m ON ds.match_id = m.match_id
)
SELECT 
    wickets AS death_wickets_lost,
    COUNT(match_id) AS total_cases,
    SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END) AS wins,
    ROUND(
        (SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(match_id)) * 100, 2
    ) AS win_rate_pct
FROM ds_wicket_wins
GROUP BY wickets
ORDER BY wickets;


-- Query 8: Most Expensive Death Over Bowlers (Economy Rate, Minimum 100 balls)
-- Business Use Case: Highlight bowlers who are liabilities in final phases (leak runs).
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(bd.delivery_id) / 6 AS overs_bowled,
    SUM(bd.runs_total) AS runs_conceded,
    ROUND(SUM(bd.runs_total) / (COUNT(bd.delivery_id) / 6.0), 2) AS economy_rate
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY bd.bowler_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 100
ORDER BY economy_rate DESC
LIMIT 10;


-- Query 9: Wicket frequency in death overs by Venue
-- Business Use Case: Identify venues where pitches decay, making death overs highly wicket-prone.
SELECT 
    v.venue_name,
    COUNT(bd.delivery_id) AS death_balls,
    COUNT(CASE WHEN bd.is_wicket = TRUE THEN 1 END) AS wickets,
    ROUND((COUNT(CASE WHEN bd.is_wicket = TRUE THEN 1 END)::DECIMAL / COUNT(bd.delivery_id)) * 100, 2) AS wicket_chance_pct
FROM ipl.matches m
JOIN ipl.venues v ON m.venue_id = v.venue_id
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY v.venue_name
HAVING COUNT(bd.delivery_id) >= 200
ORDER BY wicket_chance_pct DESC;


-- Query 10: Seasonal death overs statistics using ROLLUP
-- Business Use Case: High level subtotal reports of late scoring indicators.
SELECT 
    m.season_id,
    ds.innings,
    ROUND(AVG(ds.runs), 2) AS avg_death_runs
FROM ipl.death_over_summary ds
JOIN ipl.matches m ON ds.match_id = m.match_id
GROUP BY ROLLUP(m.season_id, ds.innings)
ORDER BY m.season_id NULLS LAST, ds.innings NULLS LAST;
