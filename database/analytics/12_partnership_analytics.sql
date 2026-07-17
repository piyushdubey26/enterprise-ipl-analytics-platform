-- ============================================================================
-- IPL Analytics Platform: Partnership Analytics
-- File: database/analytics/12_partnership_analytics.sql
-- ============================================================================

-- Query 1: Highest Partnerships by Runs (Overall)
-- Business Use Case: Highlight historical records of dominant batting pairs.
-- Optimization: Index on partnerships(match_id), players(player_name).
SELECT 
    pt.match_id,
    m.match_date,
    p1.player_name AS batsman_1,
    p2.player_name AS batsman_2,
    pt.runs_total AS partnership_runs,
    t.team_name AS team
FROM ipl.partnerships pt
JOIN ipl.matches m ON pt.match_id = m.match_id
JOIN ipl.players p1 ON pt.batsman_1_id = p1.player_id
JOIN ipl.players p2 ON pt.batsman_2_id = p2.player_id
-- resolve team using player match statistics
JOIN ipl.player_match_statistics pms ON pt.batsman_1_id = pms.player_id AND pt.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
ORDER BY pt.runs_total DESC
LIMIT 10;


-- Query 2: Highest Partnerships by Wicket Number
-- Business Use Case: Identify best recovery partnerships vs opening stands.
WITH wicket_ranked AS (
    SELECT 
        pt.partnership_id,
        pt.runs_total,
        pt.innings,
        -- Wicket number is derived as order of partnership in innings
        ROW_NUMBER() OVER (PARTITION BY pt.match_id, pt.innings ORDER BY pt.partnership_id) AS wicket_num,
        pt.batsman_1_id,
        pt.batsman_2_id,
        pt.match_id
    FROM ipl.partnerships pt
),
max_wicket_partnerships AS (
    SELECT 
        wicket_num,
        MAX(runs_total) AS max_runs
    FROM wicket_ranked
    GROUP BY wicket_num
)
SELECT 
    mwp.wicket_num,
    mwp.max_runs AS highest_runs,
    p1.player_name AS batsman_1,
    p2.player_name AS batsman_2,
    m.match_date
FROM max_wicket_partnerships mwp
JOIN wicket_ranked wr ON mwp.wicket_num = wr.wicket_num AND mwp.max_runs = wr.runs_total
JOIN ipl.players p1 ON wr.batsman_1_id = p1.player_id
JOIN ipl.players p2 ON wr.batsman_2_id = p2.player_id
JOIN ipl.matches m ON wr.match_id = m.match_id
WHERE mwp.wicket_num <= 10
ORDER BY mwp.wicket_num;


-- Query 3: Most Frequent Batting Pairs (Innings together)
-- Business Use Case: Identify regular opening or middle-order partners.
SELECT 
    CASE WHEN batsman_1_id < batsman_2_id THEN batsman_1_id ELSE batsman_2_id END AS b1,
    CASE WHEN batsman_1_id < batsman_2_id THEN batsman_2_id ELSE batsman_1_id END AS b2,
    p1.player_name AS player_a,
    p2.player_name AS player_b,
    COUNT(DISTINCT pt.match_id) AS innings_together,
    SUM(pt.runs_total) AS total_runs_accumulated
FROM ipl.partnerships pt
JOIN ipl.players p1 ON (CASE WHEN batsman_1_id < batsman_2_id THEN batsman_1_id ELSE batsman_2_id END) = p1.player_id
JOIN ipl.players p2 ON (CASE WHEN batsman_1_id < batsman_2_id THEN batsman_2_id ELSE batsman_1_id END) = p2.player_id
GROUP BY 1, 2, p1.player_name, p2.player_name
ORDER BY innings_together DESC
LIMIT 10;


-- Query 4: Best Partnership Pairs by Average Runs (Minimum 10 innings)
-- Business Use Case: Highlight the most effective run-scoring duos.
WITH pair_stats AS (
    SELECT 
        CASE WHEN batsman_1_id < batsman_2_id THEN batsman_1_id ELSE batsman_2_id END AS b1,
        CASE WHEN batsman_1_id < batsman_2_id THEN batsman_2_id ELSE batsman_1_id END AS b2,
        COUNT(DISTINCT match_id) AS innings,
        SUM(runs_total) AS total_runs
    FROM ipl.partnerships
    GROUP BY 1, 2
    HAVING COUNT(DISTINCT match_id) >= 10
)
SELECT 
    p1.player_name AS player_a,
    p2.player_name AS player_b,
    ps.innings,
    ps.total_runs,
    ROUND(ps.total_runs::DECIMAL / ps.innings, 2) AS average_runs_per_partnership
FROM pair_stats ps
JOIN ipl.players p1 ON ps.b1 = p1.player_id
JOIN ipl.players p2 ON ps.b2 = p2.player_id
ORDER BY average_runs_per_partnership DESC
LIMIT 10;


-- Query 5: Partnership Century and Half-Century Counters
-- Business Use Case: Track overall team-level milestones.
SELECT 
    t.team_name,
    SUM(CASE WHEN pt.runs_total >= 50 AND pt.runs_total < 100 THEN 1 ELSE 0 END) AS half_century_partnerships,
    SUM(CASE WHEN pt.runs_total >= 100 THEN 1 ELSE 0 END) AS century_partnerships,
    COUNT(pt.partnership_id) AS total_partnerships
FROM ipl.partnerships pt
JOIN ipl.player_match_statistics pms ON pt.batsman_1_id = pms.player_id AND pt.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
GROUP BY t.team_name
ORDER BY century_partnerships DESC, half_century_partnerships DESC;


-- Query 6: Average Partnership Contributions to Team Total
-- Business Use Case: Measure if team totals are driven by single massive stands.
WITH match_totals AS (
    SELECT match_id, innings, SUM(runs_total) AS innings_total
    FROM ipl.ball_by_ball_deliveries
    GROUP BY match_id, innings
)
SELECT 
    p1.player_name AS player_a,
    p2.player_name AS player_b,
    ROUND(AVG(pt.runs_total::DECIMAL / NULLIF(mt.innings_total, 0)) * 100, 2) AS average_innings_contribution_pct
FROM ipl.partnerships pt
JOIN match_totals mt ON pt.match_id = mt.match_id AND pt.innings = mt.innings
JOIN ipl.players p1 ON pt.batsman_1_id = p1.player_id
JOIN ipl.players p2 ON pt.batsman_2_id = p2.player_id
GROUP BY p1.player_name, p2.player_name
HAVING COUNT(pt.partnership_id) >= 10
ORDER BY average_innings_contribution_pct DESC
LIMIT 10;


-- Query 7: Team-wise Average Partnership Runs
-- Business Use Case: Evaluate batting cohesion per team.
SELECT 
    t.team_name,
    COUNT(pt.partnership_id) AS partnerships_count,
    SUM(pt.runs_total) AS runs_scored,
    ROUND(AVG(pt.runs_total), 2) AS average_partnership_runs
FROM ipl.partnerships pt
JOIN ipl.player_match_statistics pms ON pt.batsman_1_id = pms.player_id AND pt.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
GROUP BY t.team_name
ORDER BY average_partnership_runs DESC;


-- Query 8: Century Partnerships details by Season
-- Business Use Case: Media stats logs for seasonal highlights.
SELECT 
    m.season_id,
    p1.player_name AS batsman_a,
    p2.player_name AS batsman_b,
    pt.runs_total,
    t.team_abbr
FROM ipl.partnerships pt
JOIN ipl.matches m ON pt.match_id = m.match_id
JOIN ipl.players p1 ON pt.batsman_1_id = p1.player_id
JOIN ipl.players p2 ON pt.batsman_2_id = p2.player_id
JOIN ipl.player_match_statistics pms ON pt.batsman_1_id = pms.player_id AND pt.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
WHERE pt.runs_total >= 100
ORDER BY m.season_id DESC, pt.runs_total DESC;


-- Query 9: Partnership runs grouped by season and team (ROLLUP)
-- Business Use Case: Generate yearly team batting metrics subtotal grids.
SELECT 
    m.season_id,
    t.team_name,
    SUM(pt.runs_total) AS total_partnership_runs
FROM ipl.partnerships pt
JOIN ipl.matches m ON pt.match_id = m.match_id
JOIN ipl.player_match_statistics pms ON pt.batsman_1_id = pms.player_id AND pt.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
GROUP BY ROLLUP(m.season_id, t.team_name)
ORDER BY m.season_id NULLS LAST, total_partnership_runs DESC NULLS LAST;


-- Query 10: Century Partnerships with highest strike rates
-- Business Use Case: Identify highly aggressive record-breaking stands.
-- Note: Average strike rate of partnership is estimated as total runs / total deliveries (approximated here)
WITH partnership_deliveries AS (
    SELECT 
        match_id,
        innings,
        batsman_id,
        COUNT(delivery_id) AS balls_faced
    FROM ipl.ball_by_ball_deliveries
    GROUP BY match_id, innings, batsman_id
)
SELECT 
    p1.player_name AS batsman_a,
    p2.player_name AS batsman_b,
    pt.runs_total,
    (pd1.balls_faced + pd2.balls_faced) AS combined_balls,
    ROUND((pt.runs_total::DECIMAL / NULLIF((pd1.balls_faced + pd2.balls_faced), 0)) * 100.0, 2) AS estimated_partnership_sr
FROM ipl.partnerships pt
JOIN ipl.players p1 ON pt.batsman_1_id = p1.player_id
JOIN ipl.players p2 ON pt.batsman_2_id = p2.player_id
LEFT JOIN partnership_deliveries pd1 ON pt.match_id = pd1.match_id AND pt.innings = pd1.innings AND pt.batsman_1_id = pd1.batsman_id
LEFT JOIN partnership_deliveries pd2 ON pt.match_id = pd2.match_id AND pt.innings = pd2.innings AND pt.batsman_2_id = pd2.batsman_id
WHERE pt.runs_total >= 100
ORDER BY estimated_partnership_sr DESC NULLS LAST
LIMIT 10;
