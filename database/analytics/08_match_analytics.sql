-- ============================================================================
-- IPL Analytics Platform: Match Analytics
-- File: database/analytics/08_match_analytics.sql
-- ============================================================================

-- Query 1: Highest Successful Run Chases
-- Business Use Case: Retrospective review of record-breaking chases.
-- Optimization: Index on ball_by_ball_deliveries(match_id, innings).
WITH innings_scores AS (
    SELECT 
        match_id,
        SUM(CASE WHEN innings = 1 THEN runs_total ELSE 0 END) AS first_innings_score,
        SUM(CASE WHEN innings = 2 THEN runs_total ELSE 0 END) AS second_innings_score
    FROM ipl.ball_by_ball_deliveries
    GROUP BY match_id
)
SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS batting_first,
    t2.team_name AS chasing_team,
    iscr.first_innings_score,
    iscr.second_innings_score AS runs_chased,
    v.venue_name
FROM ipl.matches m
JOIN innings_scores iscr ON m.match_id = iscr.match_id
JOIN ipl.teams t1 ON m.team_1_id = t1.team_id
JOIN ipl.teams t2 ON m.team_2_id = t2.team_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
-- Chasing team won and chase was successful
WHERE m.winner_id = m.team_2_id
ORDER BY runs_chased DESC
LIMIT 10;


-- Query 2: Lowest Totals Defended Successfully
-- Business Use Case: Highlight extreme low-scoring matches defended by bowling performance.
WITH first_innings_totals AS (
    SELECT 
        match_id,
        SUM(runs_total) AS runs
    FROM ipl.ball_by_ball_deliveries
    WHERE innings = 1
    GROUP BY match_id
)
SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS defending_team,
    t2.team_name AS chasing_team,
    fit.runs AS score_defended,
    v.venue_name
FROM ipl.matches m
JOIN first_innings_totals fit ON m.match_id = fit.match_id
JOIN ipl.teams t1 ON m.team_1_id = t1.team_id
JOIN ipl.teams t2 ON m.team_2_id = t2.team_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
-- Defending team won
WHERE m.winner_id = m.team_1_id
ORDER BY score_defended ASC
LIMIT 10;


-- Query 3: Match Outcomes with Smallest Win Margins
-- Business Use Case: Pinpoint exciting, close encounters (win by 1 run or Super Over).
SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS team_a,
    t2.team_name AS team_b,
    win.team_name AS winner,
    m.result_type,
    m.win_margin
FROM ipl.matches m
JOIN ipl.teams t1 ON m.team_1_id = t1.team_id
JOIN ipl.teams t2 ON m.team_2_id = t2.team_id
JOIN ipl.teams win ON m.winner_id = win.team_id
WHERE m.result_type = 'runs' AND m.win_margin = 1
ORDER BY m.match_date DESC;


-- Query 4: Match Outcomes with Largest Run Win Margins
-- Business Use Case: Identify most dominant team performances.
SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS winner,
    t2.team_name AS loser,
    m.win_margin AS run_margin,
    v.venue_name
FROM ipl.matches m
JOIN ipl.teams t1 ON m.winner_id = t1.team_id
JOIN ipl.teams t2 ON (CASE WHEN m.winner_id = m.team_1_id THEN m.team_2_id ELSE m.team_1_id END) = t2.team_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
WHERE m.result_type = 'runs'
ORDER BY m.win_margin DESC
LIMIT 10;


-- Query 5: Toss Winner Success Rate
-- Business Use Case: Verify if winning the toss provides a significant statistical advantage overall.
SELECT 
    COUNT(m.match_id) AS total_matches,
    SUM(CASE WHEN td.toss_winner_id = m.winner_id THEN 1 ELSE 0 END) AS toss_and_match_wins,
    ROUND(
        (SUM(CASE WHEN td.toss_winner_id = m.winner_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(m.match_id)) * 100, 2
    ) AS toss_win_advantage_pct
FROM ipl.matches m
JOIN ipl.toss_details td ON m.match_id = td.match_id;


-- Query 6: Toss Winner Decision Advantage
-- Business Use Case: Evaluate which toss decision strategy (bat vs field) historically converts better.
SELECT 
    td.toss_decision,
    COUNT(m.match_id) AS matches_count,
    SUM(CASE WHEN td.toss_winner_id = m.winner_id THEN 1 ELSE 0 END) AS toss_and_match_wins,
    ROUND(
        (SUM(CASE WHEN td.toss_winner_id = m.winner_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(m.match_id)) * 100, 2
    ) AS decision_success_pct
FROM ipl.matches m
JOIN ipl.toss_details td ON m.match_id = td.match_id
GROUP BY td.toss_decision;


-- Query 7: Top Player of the Match Recipients
-- Business Use Case: Highlight the most clutch individual match-winners.
SELECT 
    p.player_id,
    p.player_name,
    COUNT(m.match_id) AS pom_awards_count
FROM ipl.matches m
JOIN ipl.players p ON m.player_of_match_id = p.player_id
GROUP BY p.player_id, p.player_name
ORDER BY pom_awards_count DESC
LIMIT 10;


-- Query 8: Highest Scoring Combined Run matches (Aggregated Match Scores)
-- Business Use Case: Track overall high-action matches for entertainment insights.
SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS team_a,
    t2.team_name AS team_b,
    SUM(bd.runs_total) AS match_total_runs,
    v.venue_name
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
JOIN ipl.teams t1 ON m.team_1_id = t1.team_id
JOIN ipl.teams t2 ON m.team_2_id = t2.team_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
GROUP BY m.match_id, m.match_date, t1.team_name, t2.team_name, v.venue_name
ORDER BY match_total_runs DESC
LIMIT 10;


-- Query 9: High Wicket aggregates (combined match wickets)
-- Business Use Case: Identify matches characterized by exceptional bowler dominance.
SELECT 
    m.match_id,
    m.match_date,
    t1.team_name AS team_a,
    t2.team_name AS team_b,
    COUNT(CASE WHEN bd.is_wicket = TRUE THEN 1 END) AS match_total_wickets,
    v.venue_name
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
JOIN ipl.teams t1 ON m.team_1_id = t1.team_id
JOIN ipl.teams t2 ON m.team_2_id = t2.team_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
GROUP BY m.match_id, m.match_date, t1.team_name, t2.team_name, v.venue_name
ORDER BY match_total_wickets DESC
LIMIT 10;


-- Query 10: Match outcomes summary grouping sets
-- Business Use Case: High level grouping for yearly report sub-totals.
SELECT 
    m.season_id,
    m.result_type,
    COUNT(m.match_id) AS match_count
FROM ipl.matches m
GROUP BY GROUPING SETS (
    (m.season_id, m.result_type),
    (m.season_id),
    ()
)
ORDER BY m.season_id NULLS LAST, m.result_type NULLS LAST;
