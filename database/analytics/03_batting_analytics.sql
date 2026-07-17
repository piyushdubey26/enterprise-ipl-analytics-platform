-- ============================================================================
-- IPL Analytics Platform: Batting Analytics
-- File: database/analytics/03_batting_analytics.sql
-- ============================================================================

-- Query 1: Orange Cap Contenders (Top Run Scorers by Season)
-- Business Use Case: Find top run-scorer profiles per season for league awards.
-- Optimization: Index on batting_statistics(match_id), matches(season_id).
WITH season_runs AS (
    SELECT 
        bs.player_id,
        m.season_id,
        SUM(bs.runs_scored) AS total_runs,
        RANK() OVER (PARTITION BY m.season_id ORDER BY SUM(bs.runs_scored) DESC) AS run_rank
    FROM ipl.batting_statistics bs
    JOIN ipl.matches m ON bs.match_id = m.match_id
    GROUP BY bs.player_id, m.season_id
)
SELECT 
    sr.season_id,
    p.player_name,
    sr.total_runs
FROM season_runs sr
JOIN ipl.players p ON sr.player_id = p.player_id
WHERE sr.run_rank = 1
ORDER BY sr.season_id DESC;


-- Query 2: Boundary Percentage Analysis
-- Business Use Case: Find high-impact boundary-hitting batsmen.
-- Optimization: Index on batting_statistics(player_id, runs_scored).
SELECT 
    p.player_id,
    p.player_name,
    SUM(bs.runs_scored) AS total_runs,
    SUM(bs.fours) AS total_fours,
    SUM(bs.sixes) AS total_sixes,
    -- Boundary runs = (fours * 4) + (sixes * 6)
    ROUND(
        (((SUM(bs.fours) * 4) + (SUM(bs.sixes) * 6))::DECIMAL / NULLIF(SUM(bs.runs_scored), 0)) * 100, 2
    ) AS boundary_runs_pct
FROM ipl.batting_statistics bs
JOIN ipl.players p ON bs.player_id = p.player_id
GROUP BY p.player_id, p.player_name
HAVING SUM(bs.runs_scored) >= 500
ORDER BY boundary_runs_pct DESC
LIMIT 10;


-- Query 3: Dot Ball Percentage Analysis
-- Business Use Case: Identify anchor batsmen vs heavy dot ball accumulators.
-- Optimization: Index on ball_by_ball_deliveries(batsman_id, runs_batsman).
WITH batsman_dots AS (
    SELECT 
        batsman_id,
        COUNT(delivery_id) AS total_balls_faced,
        SUM(CASE WHEN runs_batsman = 0 AND extra_type IS NULL THEN 1 ELSE 0 END) AS dot_balls
    FROM ipl.ball_by_ball_deliveries
    GROUP BY batsman_id
)
SELECT 
    p.player_id,
    p.player_name,
    bd.total_balls_faced,
    bd.dot_balls,
    ROUND((bd.dot_balls::DECIMAL / NULLIF(bd.total_balls_faced, 0)) * 100, 2) AS dot_ball_pct
FROM batsman_dots bd
JOIN ipl.players p ON bd.batsman_id = p.player_id
WHERE bd.total_balls_faced >= 200
ORDER BY dot_ball_pct ASC -- lowest dot ball pct is best rotating strike
LIMIT 10;


-- Query 4: Best Powerplay Openers (Overs 0-5)
-- Business Use Case: Evaluate openers' ability to maximize the early fielding restrictions.
-- Optimization: Index on ball_by_ball_deliveries(over_num).
SELECT 
    bd.batsman_id,
    p.player_name,
    SUM(bd.runs_batsman) AS powerplay_runs,
    COUNT(bd.delivery_id) AS powerplay_balls,
    ROUND((SUM(bd.runs_batsman)::DECIMAL / NULLIF(COUNT(bd.delivery_id), 0)) * 100.0, 2) AS powerplay_strike_rate
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.batsman_id = p.player_id
WHERE bd.over_num BETWEEN 0 AND 5
GROUP BY bd.batsman_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 100
ORDER BY powerplay_runs DESC
LIMIT 10;


-- Query 5: Best Finishers (Overs 16-19)
-- Business Use Case: Find players who score rapidly under high pressure in the death overs.
-- Optimization: Index on ball_by_ball_deliveries(over_num, batsman_id).
SELECT 
    bd.batsman_id,
    p.player_name,
    SUM(bd.runs_batsman) AS death_over_runs,
    COUNT(bd.delivery_id) AS death_over_balls,
    ROUND((SUM(bd.runs_batsman)::DECIMAL / NULLIF(COUNT(bd.delivery_id), 0)) * 100.0, 2) AS death_over_strike_rate
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.batsman_id = p.player_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY bd.batsman_id, p.player_name
HAVING SUM(bd.runs_batsman) >= 150
ORDER BY death_over_strike_rate DESC
LIMIT 10;


-- Query 6: Highest Career Batting Average (Minimum 20 matches)
-- Business Use Case: Spot high-value anchor batsmen.
SELECT 
    p.player_id,
    p.player_name,
    pcs.matches_played,
    pcs.total_runs,
    pcs.batting_average
FROM ipl.player_career_statistics pcs
JOIN ipl.players p ON pcs.player_id = p.player_id
WHERE pcs.matches_played >= 20
ORDER BY pcs.batting_average DESC
LIMIT 10;


-- Query 7: Highest Strike Rates (Minimum 300 runs)
-- Business Use Case: Spot hard-hitting batsman prospects.
SELECT 
    p.player_id,
    p.player_name,
    pcs.total_runs,
    pcs.batting_strike_rate
FROM ipl.player_career_statistics pcs
JOIN ipl.players p ON pcs.player_id = p.player_id
WHERE pcs.total_runs >= 300
ORDER BY pcs.batting_strike_rate DESC
LIMIT 10;


-- Query 8: Acceleration Index (Match-level SR shift)
-- Business Use Case: Measure how much a batsman accelerates their scoring over the course of their innings.
WITH innings_scores AS (
    SELECT 
        match_id,
        batsman_id,
        SUM(runs_batsman) AS total_runs,
        COUNT(delivery_id) AS total_balls
    FROM ipl.ball_by_ball_deliveries
    GROUP BY match_id, batsman_id
    HAVING COUNT(delivery_id) >= 20
),
first_half_stats AS (
    -- First 10 balls faced by batsman in that match
    SELECT 
        match_id,
        batsman_id,
        SUM(runs_batsman) AS runs_10,
        COUNT(delivery_id) AS balls_10
    FROM (
        SELECT 
            match_id,
            batsman_id,
            runs_batsman,
            delivery_id,
            ROW_NUMBER() OVER (PARTITION BY match_id, batsman_id ORDER BY over_num, ball_num) AS ball_seq
        FROM ipl.ball_by_ball_deliveries
    ) t
    WHERE ball_seq <= 10
    GROUP BY match_id, batsman_id
)
SELECT 
    p.player_name,
    COUNT(i.match_id) AS qualified_innings,
    ROUND(AVG((i.total_runs - fh.runs_10)::DECIMAL / NULLIF((i.total_balls - fh.balls_10), 0) * 100.0), 2) AS avg_post_10_sr,
    ROUND(AVG(fh.runs_10::DECIMAL / fh.balls_10 * 100.0), 2) AS avg_pre_10_sr
FROM innings_scores i
JOIN first_half_stats fh ON i.match_id = fh.match_id AND i.batsman_id = fh.batsman_id
JOIN ipl.players p ON i.batsman_id = p.player_id
GROUP BY p.player_name
HAVING COUNT(i.match_id) >= 10
ORDER BY avg_post_10_sr DESC
LIMIT 10;


-- Query 9: Orange Cap Consistency (Top 3 ranks history)
-- Business Use Case: Find batsmen who consistently rank in the top tier season after season.
WITH seasonal_ranks AS (
    SELECT 
        bs.player_id,
        m.season_id,
        SUM(bs.runs_scored) AS season_runs,
        DENSE_RANK() OVER (PARTITION BY m.season_id ORDER BY SUM(bs.runs_scored) DESC) AS run_rank
    FROM ipl.batting_statistics bs
    JOIN ipl.matches m ON bs.match_id = m.match_id
    GROUP BY bs.player_id, m.season_id
)
SELECT 
    p.player_name,
    COUNT(CASE WHEN run_rank <= 5 THEN 1 END) AS top_5_finishes,
    SUM(season_runs) AS overall_runs
FROM seasonal_ranks sr
JOIN ipl.players p ON sr.player_id = p.player_id
GROUP BY p.player_name
HAVING COUNT(CASE WHEN run_rank <= 5 THEN 1 END) >= 2
ORDER BY top_5_finishes DESC, overall_runs DESC;


-- Query 10: Performance at critical batting positions (Positions 3 & 4)
-- Business Use Case: Standardize comparisons for middle order anchors.
SELECT 
    bs.player_id,
    p.player_name,
    COUNT(bs.match_id) AS middle_order_innings,
    SUM(bs.runs_scored) AS middle_order_runs,
    ROUND(AVG(bs.strike_rate), 2) AS middle_order_avg_sr
FROM ipl.batting_statistics bs
JOIN ipl.players p ON bs.player_id = p.player_id
JOIN ipl.player_match_statistics pms ON bs.player_id = pms.player_id AND bs.match_id = pms.match_id
JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
WHERE pr.role_name = 'Batsman' -- middle order specialist filters can go here
GROUP BY bs.player_id, p.player_name
HAVING COUNT(bs.match_id) >= 10
ORDER BY middle_order_runs DESC
LIMIT 10;
