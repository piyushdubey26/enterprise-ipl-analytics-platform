-- ============================================================================
-- IPL Analytics Platform: Season Analytics
-- File: database/analytics/09_season_analytics.sql
-- ============================================================================

-- Query 1: Seasonal aggregates (Runs, Wickets, Average Scores)
-- Business Use Case: Analyze overall run-scoring trends across league history.
-- Optimization: Index on ball_by_ball_deliveries(match_id), matches(season_id).
SELECT 
    vws.season_id,
    vws.total_matches,
    vws.total_runs_scored,
    vws.total_wickets_taken,
    ROUND(vws.total_runs_scored::DECIMAL / vws.total_matches, 2) AS avg_runs_per_match,
    ROUND(vws.total_runs_scored::DECIMAL / (vws.total_wickets_taken), 2) AS league_batting_average
FROM ipl.vw_season_summary vws
ORDER BY vws.season_id DESC;


-- Query 2: Season Winner and Win Ratios
-- Business Use Case: Establish which seasons were dominated vs highly competitive.
WITH seasonal_winner_stats AS (
    SELECT 
        ts.season_id,
        t.team_name AS winner_name,
        ts.matches_won,
        ts.matches_played,
        ROUND((ts.matches_won::NUMERIC / ts.matches_played) * 100, 2) AS winner_win_pct
    FROM ipl.seasons s
    JOIN ipl.teams t ON s.winner_team_id = t.team_id
    JOIN ipl.team_statistics ts ON s.winner_team_id = ts.team_id AND s.season_id = ts.season_id
)
SELECT 
    season_id,
    winner_name,
    matches_played,
    matches_won,
    winner_win_pct
FROM seasonal_winner_stats
ORDER BY season_id DESC;


-- Query 3: Season Orange & Purple Cap winners combined
-- Business Use Case: Summarize the primary league stars in single lookups.
WITH orange_cap AS (
    SELECT 
        m.season_id,
        p.player_name AS orange_cap_winner,
        SUM(bs.runs_scored) AS runs,
        ROW_NUMBER() OVER (PARTITION BY m.season_id ORDER BY SUM(bs.runs_scored) DESC) AS rank
    FROM ipl.batting_statistics bs
    JOIN ipl.matches m ON bs.match_id = m.match_id
    JOIN ipl.players p ON bs.player_id = p.player_id
    GROUP BY m.season_id, p.player_name
),
purple_cap AS (
    SELECT 
        m.season_id,
        p.player_name AS purple_cap_winner,
        SUM(bos.wickets_taken) AS wickets,
        ROW_NUMBER() OVER (PARTITION BY m.season_id ORDER BY SUM(bos.wickets_taken) DESC) AS rank
    FROM ipl.bowling_statistics bos
    JOIN ipl.matches m ON bos.match_id = m.match_id
    JOIN ipl.players p ON bos.player_id = p.player_id
    GROUP BY m.season_id, p.player_name
)
SELECT 
    oc.season_id,
    oc.orange_cap_winner,
    oc.runs AS orange_cap_runs,
    pc.purple_cap_winner,
    pc.wickets AS purple_cap_wickets
FROM orange_cap oc
JOIN purple_cap pc ON oc.season_id = pc.season_id
WHERE oc.rank = 1 AND pc.rank = 1
ORDER BY oc.season_id DESC;


-- Query 4: Average Boundaries Frequency YoY (fours and sixes)
-- Business Use Case: Analyze if the league is becoming more aggressive over time.
SELECT 
    m.season_id,
    COUNT(DISTINCT m.match_id) AS matches,
    SUM(CASE WHEN bd.runs_batsman = 4 THEN 1 ELSE 0 END) AS total_fours,
    SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END) AS total_sixes,
    ROUND(SUM(CASE WHEN bd.runs_batsman = 4 THEN 1 ELSE 0 END)::DECIMAL / COUNT(DISTINCT m.match_id), 1) AS avg_fours_per_match,
    ROUND(SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END)::DECIMAL / COUNT(DISTINCT m.match_id), 1) AS avg_sixes_per_match
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
GROUP BY m.season_id
ORDER BY m.season_id DESC;


-- Query 5: Season-wise Run Rates (Average runs scored per over)
-- Business Use Case: Quantify pacing changes (e.g. impact player rule effect in recent seasons).
SELECT 
    m.season_id,
    SUM(bd.runs_total) AS runs,
    COUNT(bd.delivery_id) AS balls,
    ROUND((SUM(bd.runs_total)::DECIMAL / COUNT(bd.delivery_id)) * 6.0, 2) AS run_rate
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
GROUP BY m.season_id
ORDER BY m.season_id DESC;


-- Query 6: Toss Winner Decision Success rate YoY
-- Business Use Case: Evaluate if toss decisions have drifted over years (e.g. chasing becoming dominant).
SELECT 
    m.season_id,
    td.toss_decision,
    COUNT(m.match_id) AS total_matches,
    SUM(CASE WHEN m.winner_id = td.toss_winner_id THEN 1 ELSE 0 END) AS matches_won_by_toss_winner,
    ROUND(
        (SUM(CASE WHEN m.winner_id = td.toss_winner_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(m.match_id)) * 100, 2
    ) AS toss_win_advantage_pct
FROM ipl.matches m
JOIN ipl.toss_details td ON m.match_id = td.match_id
GROUP BY m.season_id, td.toss_decision
ORDER BY m.season_id DESC, td.toss_decision;


-- Query 7: Season MVPs (Fantasy points leaders by season)
-- Business Use Case: Highlight seasonal MVP for contract value reviews.
SELECT 
    season_id,
    player_name,
    total_fantasy_points
FROM ipl.vw_fantasy_leaderboard
WHERE season_rank = 1
ORDER BY season_id DESC;


-- Query 8: Average Win Margins YoY (Balance metrics)
-- Business Use Case: Find seasons that had the most competitive/close matches.
SELECT 
    season_id,
    COUNT(match_id) AS matches_played,
    ROUND(AVG(CASE WHEN result_type = 'runs' THEN win_margin END), 2) AS avg_runs_win_margin,
    ROUND(AVG(CASE WHEN result_type = 'wickets' THEN win_margin END), 2) AS avg_wickets_win_margin
FROM ipl.matches
GROUP BY season_id
ORDER BY season_id DESC;


-- Query 9: Season standing summary CUBE grouping
-- Business Use Case: Subtotal points statistics across seasons and teams.
SELECT 
    ts.season_id,
    t.team_name,
    SUM(ts.points) AS total_points
FROM ipl.team_statistics ts
JOIN ipl.teams t ON ts.team_id = t.team_id
GROUP BY CUBE(ts.season_id, t.team_name)
ORDER BY ts.season_id NULLS LAST, total_points DESC;


-- Query 10: Percentage of matches going to Super Overs YoY
-- Business Use Case: Measure structural tight close games shifts.
SELECT 
    season_id,
    COUNT(match_id) AS total_matches,
    SUM(CASE WHEN result_type = 'tie' THEN 1 ELSE 0 END) AS super_overs,
    ROUND((SUM(CASE WHEN result_type = 'tie' THEN 1 ELSE 0 END)::DECIMAL / COUNT(match_id)) * 100, 2) AS super_over_pct
FROM ipl.matches
GROUP BY season_id
ORDER BY season_id DESC;
