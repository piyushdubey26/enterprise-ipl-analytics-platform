-- ============================================================================
-- IPL Analytics Platform: Fielding Analytics
-- File: database/analytics/05_fielding_analytics.sql
-- ============================================================================

-- Query 1: Most Career Catches (Non-Wicketkeepers)
-- Business Use Case: Find players with outstanding catching capabilities in the outfield.
-- Optimization: Index on fielding_statistics(player_id, catches).
SELECT 
    p.player_id,
    p.player_name,
    SUM(fs.catches) AS career_catches
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
LEFT JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
-- Filter out wicketkeepers to only count outfield catches
WHERE pr.role_name IS NULL OR pr.role_name <> 'Wicketkeeper'
GROUP BY p.player_id, p.player_name
ORDER BY career_catches DESC
LIMIT 10;


-- Query 2: Most Career Run-Out Involvements
-- Business Use Case: Identify the most agile fielders with high accuracy throws.
SELECT 
    p.player_id,
    p.player_name,
    SUM(fs.run_outs) AS career_run_outs
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
GROUP BY p.player_id, p.player_name
ORDER BY career_run_outs DESC
LIMIT 10;


-- Query 3: Wicketkeeper Standings (Catches + Stumpings)
-- Business Use Case: Evaluate keeper performance for franchise squad listings.
SELECT 
    p.player_id,
    p.player_name,
    SUM(fs.catches) AS keeper_catches,
    SUM(fs.stumpings) AS keeper_stumpings,
    SUM(fs.catches) + SUM(fs.stumpings) AS total_keeper_dismissals
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
WHERE pr.role_name = 'Wicketkeeper'
GROUP BY p.player_id, p.player_name
ORDER BY total_keeper_dismissals DESC
LIMIT 10;


-- Query 4: Most Catches in a Single Season
-- Business Use Case: Measure players who had exceptional fielding runs in particular years.
WITH seasonal_catches AS (
    SELECT 
        fs.player_id,
        m.season_id,
        SUM(fs.catches) AS catches,
        RANK() OVER (PARTITION BY m.season_id ORDER BY SUM(fs.catches) DESC) AS rank
    FROM ipl.fielding_statistics fs
    JOIN ipl.matches m ON fs.match_id = m.match_id
    GROUP BY fs.player_id, m.season_id
)
SELECT 
    sc.season_id,
    p.player_name,
    sc.catches AS seasonal_catches
FROM seasonal_catches sc
JOIN ipl.players p ON sc.player_id = p.player_id
WHERE sc.rank = 1
ORDER BY sc.season_id DESC;


-- Query 5: Bowlers with Best Caught & Bowled (C&B) Rates
-- Business Use Case: Identify bowlers who show high agility in catching off their own bowling.
-- Optimization: Index on ball_by_ball_deliveries(dismissal_kind, bowler_id).
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(bd.delivery_id) AS total_caught_and_bowled
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.dismissal_kind = 'caught and bowled'
GROUP BY bd.bowler_id, p.player_name
ORDER BY total_caught_and_bowled DESC
LIMIT 10;


-- Query 6: Keeper Dismissals Per Match Ratio (Efficiency Index)
-- Business Use Case: Filter keepers who contribute consistently across limited fixtures.
SELECT 
    p.player_id,
    p.player_name,
    COUNT(fs.match_id) AS matches,
    SUM(fs.catches) + SUM(fs.stumpings) AS total_dismissals,
    ROUND((SUM(fs.catches) + SUM(fs.stumpings))::DECIMAL / COUNT(fs.match_id), 2) AS dismissals_per_match
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
WHERE pr.role_name = 'Wicketkeeper'
GROUP BY p.player_id, p.player_name
HAVING COUNT(fs.match_id) >= 15
ORDER BY dismissals_per_match DESC
LIMIT 10;


-- Query 7: Direct Run-Out Hits vs Assisted Run-Outs (from deliveries logs)
-- Business Use Case: Identify fielders with accurate throws causing run outs.
-- Note: In raw deliveries, fielder column represents the thrower/receiver who completed the run out.
SELECT 
    fielder_id,
    p.player_name,
    COUNT(delivery_id) AS total_run_outs_completed
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.fielder_id = p.player_id
WHERE bd.dismissal_kind = 'run out'
GROUP BY fielder_id, p.player_name
ORDER BY total_run_outs_completed DESC
LIMIT 10;


-- Query 8: Outfield Catching Distribution (Catches grouping sets)
-- Business Use Case: Compare seasonal catching contributions of different players.
SELECT 
    fs.player_id,
    p.player_name,
    m.season_id,
    SUM(fs.catches) AS total_catches
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.matches m ON fs.match_id = m.match_id
GROUP BY GROUPING SETS (
    (fs.player_id, p.player_name, m.season_id),
    (fs.player_id, p.player_name),
    (m.season_id)
)
ORDER BY total_catches DESC;


-- Query 9: Wicketkeeper Dismissals YoY delta
-- Business Use Case: Assess if a keeper's agility is declining or improving over years.
WITH keeper_stats AS (
    SELECT 
        fs.player_id,
        p.player_name,
        m.season_id,
        SUM(fs.catches) + SUM(fs.stumpings) AS dismissals
    FROM ipl.fielding_statistics fs
    JOIN ipl.players p ON fs.player_id = p.player_id
    JOIN ipl.matches m ON fs.match_id = m.match_id
    JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
    JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
    WHERE pr.role_name = 'Wicketkeeper'
    GROUP BY fs.player_id, p.player_name, m.season_id
)
SELECT 
    player_name,
    season_id,
    dismissals AS current_season_dismissals,
    COALESCE(LAG(dismissals) OVER (PARTITION BY player_id ORDER BY season_id), 0) AS prev_season_dismissals,
    dismissals - COALESCE(LAG(dismissals) OVER (PARTITION BY player_id ORDER BY season_id), 0) AS dismissals_delta
FROM keeper_stats
ORDER BY player_name, season_id;


-- Query 10: Best Outfield Fielders (Ratio of catches caught vs runs given on field - proxy)
-- Business Use Case: Highlight fielders who offset run margins with athletic catching.
SELECT 
    fs.player_id,
    p.player_name,
    COUNT(fs.match_id) AS matches,
    SUM(fs.catches) AS catches,
    SUM(fs.run_outs) AS run_outs,
    ROUND((SUM(fs.catches) + SUM(fs.run_outs))::DECIMAL / COUNT(fs.match_id), 2) AS defensive_contributions_per_match
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
GROUP BY fs.player_id, p.player_name
ORDER BY defensive_contributions_per_match DESC
LIMIT 10;
