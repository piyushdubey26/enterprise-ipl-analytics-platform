-- ============================================================================
-- IPL Analytics Platform: Player Analytics
-- File: database/analytics/01_player_analytics.sql
-- ============================================================================

-- Query 1: Player Consistency Index (Batting)
-- Business Use Case: Find batsmen with stable run-scoring profiles (low standard deviation, high average).
-- Optimization: Index on batting_statistics(player_id, runs_scored).
WITH player_innings AS (
    SELECT 
        player_id,
        COUNT(match_id) AS innings_played,
        SUM(runs_scored) AS total_runs,
        AVG(runs_scored) AS avg_runs,
        STDDEV(runs_scored) AS stddev_runs
    FROM ipl.batting_statistics
    GROUP BY player_id
    HAVING COUNT(match_id) >= 15
)
SELECT 
    p.player_id,
    p.player_name,
    pi.innings_played,
    pi.total_runs,
    ROUND(pi.avg_runs, 2) AS batting_average,
    ROUND(pi.stddev_runs, 2) AS run_standard_deviation,
    -- Coefficient of Variation (lower is more consistent)
    ROUND((pi.stddev_runs / pi.avg_runs) * 100, 2) AS coefficient_of_variation
FROM player_innings pi
JOIN ipl.players p ON pi.player_id = p.player_id
ORDER BY coefficient_of_variation ASC, total_runs DESC
LIMIT 10;


-- Query 2: Player Impact Score (All-Rounders)
-- Business Use Case: Rank all-rounders combining batting strike rate, runs, wickets, and economy.
-- Optimization: Index on batting_statistics(player_id), bowling_statistics(player_id).
WITH batting_agg AS (
    SELECT 
        player_id,
        SUM(runs_scored) AS total_runs,
        AVG(strike_rate) AS avg_strike_rate
    FROM ipl.batting_statistics
    GROUP BY player_id
),
bowling_agg AS (
    SELECT 
        player_id,
        SUM(wickets_taken) AS total_wickets,
        AVG(economy) AS avg_economy
    FROM ipl.bowling_statistics
    GROUP BY player_id
)
SELECT 
    p.player_id,
    p.player_name,
    COALESCE(ba.total_runs, 0) AS runs,
    ROUND(COALESCE(ba.avg_strike_rate, 0), 2) AS bat_sr,
    COALESCE(boa.total_wickets, 0) AS wickets,
    ROUND(COALESCE(boa.avg_economy, 0), 2) AS bowl_econ,
    -- Impact Score = (Runs * SR/100) + (Wickets * 25) - (Economy * 5)
    ROUND(
        (COALESCE(ba.total_runs, 0) * (COALESCE(ba.avg_strike_rate, 0) / 100.0)) + 
        (COALESCE(boa.total_wickets, 0) * 25.0) - 
        (COALESCE(boa.avg_economy, 0) * 5.0), 2
    ) AS player_impact_score
FROM ipl.players p
JOIN batting_agg ba ON p.player_id = ba.player_id
JOIN bowling_agg boa ON p.player_id = boa.player_id
WHERE ba.total_runs > 300 AND boa.total_wickets > 15
ORDER BY player_impact_score DESC
LIMIT 10;


-- Query 3: Multi-faceted All-Rounders Ranking (Using NTILE)
-- Business Use Case: Segment players into performance tiers for player auctions.
WITH stats AS (
    SELECT 
        pcs.player_id,
        p.player_name,
        pcs.total_runs,
        pcs.total_wickets
    FROM ipl.player_career_statistics pcs
    JOIN ipl.players p ON pcs.player_id = p.player_id
    WHERE pcs.total_runs >= 500 AND pcs.total_wickets >= 20
)
SELECT 
    player_id,
    player_name,
    total_runs,
    total_wickets,
    NTILE(4) OVER (ORDER BY total_runs DESC, total_wickets DESC) AS allrounder_tier
FROM stats;


-- Query 4: Player Contribution Index (Runs in Wins vs Total Runs)
-- Business Use Case: Identify players who score runs that lead directly to matches wins ("match winners").
WITH player_runs AS (
    SELECT 
        bs.player_id,
        SUM(bs.runs_scored) AS total_runs,
        SUM(CASE WHEN m.winner_id = pms.team_id THEN bs.runs_scored ELSE 0 END) AS runs_in_wins
    FROM ipl.batting_statistics bs
    JOIN ipl.matches m ON bs.match_id = m.match_id
    JOIN ipl.player_match_statistics pms ON bs.player_id = pms.player_id AND bs.match_id = pms.match_id
    GROUP BY bs.player_id
    HAVING SUM(bs.runs_scored) >= 500
)
SELECT 
    p.player_id,
    p.player_name,
    pr.total_runs,
    pr.runs_in_wins,
    ROUND((pr.runs_in_wins::DECIMAL / pr.total_runs) * 100, 2) AS win_contribution_pct
FROM player_runs pr
JOIN ipl.players p ON pr.player_id = p.player_id
ORDER BY win_contribution_pct DESC, total_runs DESC
LIMIT 10;


-- Query 5: Younger Players (Under 25) YoY Progression
-- Business Use Case: Tracks progress of young domestic players across seasons to verify development.
WITH young_players AS (
    SELECT player_id, player_name, dob
    FROM ipl.players
    WHERE dob > '2001-01-01' -- Under 25 in 2026
),
season_runs AS (
    SELECT 
        bs.player_id,
        m.season_id,
        SUM(bs.runs_scored) AS runs
    FROM ipl.batting_statistics bs
    JOIN ipl.matches m ON bs.match_id = m.match_id
    GROUP BY bs.player_id, m.season_id
)
SELECT 
    yp.player_name,
    sr.season_id,
    sr.runs AS current_season_runs,
    LAG(sr.runs) OVER (PARTITION BY sr.player_id ORDER BY sr.season_id) AS prev_season_runs,
    sr.runs - LAG(sr.runs) OVER (PARTITION BY sr.player_id ORDER BY sr.season_id) AS runs_delta
FROM season_runs sr
JOIN young_players yp ON sr.player_id = yp.player_id
ORDER BY yp.player_name, sr.season_id;


-- Query 6: Player Batting vs Bowling Dominance Index
-- Business Use Case: Categorize hybrid players into primary batsmen, primary bowlers, or true all-rounders.
SELECT 
    pcs.player_id,
    p.player_name,
    pcs.total_runs,
    pcs.total_wickets,
    CASE 
        WHEN pcs.total_runs > 2000 AND pcs.total_wickets < 5 THEN 'Batsman Dominant'
        WHEN pcs.total_runs < 200 AND pcs.total_wickets > 50 THEN 'Bowler Dominant'
        WHEN pcs.total_runs >= 1000 AND pcs.total_wickets >= 30 THEN 'True All-Rounder'
        ELSE 'Balanced Utility'
    END AS dominance_category
FROM ipl.player_career_statistics pcs
JOIN ipl.players p ON pcs.player_id = p.player_id;


-- Query 7: High Pressure Chase Performance
-- Business Use Case: Find players with high strike rates and averages during critical run chases.
-- Optimization: Index on matches(winner_id), toss_details(toss_decision).
SELECT 
    bs.player_id,
    p.player_name,
    COUNT(bs.match_id) AS innings,
    SUM(bs.runs_scored) AS chase_runs,
    ROUND(AVG(bs.strike_rate), 2) AS avg_chase_sr
FROM ipl.batting_statistics bs
JOIN ipl.players p ON bs.player_id = p.player_id
JOIN ipl.matches m ON bs.match_id = m.match_id
JOIN ipl.player_match_statistics pms ON bs.player_id = pms.player_id AND bs.match_id = pms.match_id
-- Match is a chase for the player's team (winner_id = player's team) and team batting second
WHERE (m.team_2_id = pms.team_id)
GROUP BY bs.player_id, p.player_name
HAVING COUNT(bs.match_id) >= 10
ORDER BY avg_chase_sr DESC
LIMIT 10;


-- Query 8: Career Longevity and Average Runs Per Season
-- Business Use Case: Find experienced stalwarts who maintain long-term team positions.
WITH season_aggregates AS (
    SELECT 
        bs.player_id,
        COUNT(DISTINCT m.season_id) AS seasons_active,
        SUM(bs.runs_scored) AS career_runs
    FROM ipl.batting_statistics bs
    JOIN ipl.matches m ON bs.match_id = m.match_id
    GROUP BY bs.player_id
)
SELECT 
    p.player_id,
    p.player_name,
    sa.seasons_active,
    sa.career_runs,
    ROUND(sa.career_runs::DECIMAL / sa.seasons_active, 2) AS average_runs_per_season
FROM season_aggregates sa
JOIN ipl.players p ON sa.player_id = p.player_id
WHERE sa.seasons_active >= 5
ORDER BY career_runs DESC
LIMIT 10;


-- Query 9: Most Active Fielders (Runs Prevented Index)
-- Business Use Case: Highlight players with superior defensive contributions in the field.
SELECT 
    fs.player_id,
    p.player_name,
    SUM(fs.catches) AS total_catches,
    SUM(fs.run_outs) AS total_run_outs,
    SUM(fs.stumpings) AS total_stumpings,
    -- Defensive score = Catches*1 + Run_outs*2 + Stumpings*2
    (SUM(fs.catches) * 1) + (SUM(fs.run_outs) * 2) + (SUM(fs.stumpings) * 2) AS defensive_impact_score
FROM ipl.fielding_statistics fs
JOIN ipl.players p ON fs.player_id = p.player_id
GROUP BY fs.player_id, p.player_name
ORDER BY defensive_impact_score DESC
LIMIT 10;


-- Query 10: Player Milestone Conversion Rate
-- Business Use Case: Find batsmen who convert 30s and 40s into match-winning half-centuries.
WITH milestones AS (
    SELECT 
        player_id,
        SUM(CASE WHEN runs_scored >= 30 THEN 1 ELSE 0 END) AS scores_30_plus,
        SUM(CASE WHEN runs_scored >= 50 THEN 1 ELSE 0 END) AS scores_50_plus
    FROM ipl.batting_statistics
    GROUP BY player_id
    HAVING SUM(CASE WHEN runs_scored >= 30 THEN 1 ELSE 0 END) >= 10
)
SELECT 
    p.player_id,
    p.player_name,
    m.scores_30_plus,
    m.scores_50_plus,
    ROUND((m.scores_50_plus::DECIMAL / m.scores_30_plus) * 100, 2) AS conversion_rate_pct
FROM milestones m
JOIN ipl.players p ON m.player_id = p.player_id
ORDER BY conversion_rate_pct DESC
LIMIT 10;
