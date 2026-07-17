-- ============================================================================
-- IPL Analytics Platform: Bowling Analytics
-- File: database/analytics/04_bowling_analytics.sql
-- ============================================================================

-- Query 1: Purple Cap Contenders (Top Wicket-Takers by Season)
-- Business Use Case: Find top season wicket-taker profiles for league awards.
-- Optimization: Index on bowling_statistics(match_id), matches(season_id).
WITH season_wickets AS (
    SELECT 
        bos.player_id,
        m.season_id,
        SUM(bos.wickets_taken) AS total_wickets,
        RANK() OVER (PARTITION BY m.season_id ORDER BY SUM(bos.wickets_taken) DESC) AS wicket_rank
    FROM ipl.bowling_statistics bos
    JOIN ipl.matches m ON bos.match_id = m.match_id
    GROUP BY bos.player_id, m.season_id
)
SELECT 
    sw.season_id,
    p.player_name,
    sw.total_wickets
FROM season_wickets sw
JOIN ipl.players p ON sw.player_id = p.player_id
WHERE sw.wicket_rank = 1
ORDER BY sw.season_id DESC;


-- Query 2: Most Economical Bowlers (Overall, Minimum 50 overs)
-- Business Use Case: Identify players who can choke runs in middle overs.
-- Optimization: Index on bowling_statistics(player_id, economy).
SELECT 
    p.player_id,
    p.player_name,
    SUM(bos.overs_bowled) AS career_overs,
    SUM(bos.runs_conceded) AS runs_given,
    ROUND(SUM(bos.runs_conceded) / (SUM(ipl.fn_convert_overs_to_balls(bos.overs_bowled)) / 6.0), 2) AS career_economy
FROM ipl.bowling_statistics bos
JOIN ipl.players p ON bos.player_id = p.player_id
GROUP BY p.player_id, p.player_name
HAVING SUM(bos.overs_bowled) >= 50
ORDER BY career_economy ASC
LIMIT 10;


-- Query 3: Best Powerplay Bowlers (Overs 0-5)
-- Business Use Case: Find bowlers who strike early and keep runs tight under fielding restrictions.
-- Optimization: Index on ball_by_ball_deliveries(over_num, bowler_id).
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(CASE WHEN bd.is_wicket = TRUE AND bd.dismissal_kind NOT IN ('run out', 'retired hurt') THEN 1 END) AS powerplay_wickets,
    ROUND(SUM(bd.runs_total) / (COUNT(bd.delivery_id) / 6.0), 2) AS powerplay_economy
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 0 AND 5
GROUP BY bd.bowler_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 120
ORDER BY powerplay_wickets DESC, powerplay_economy ASC
LIMIT 10;


-- Query 4: Best Death Over Bowlers (Overs 15-19)
-- Business Use Case: Highlight specialists who bowl defensively in high-stress closing overs.
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(CASE WHEN bd.is_wicket = TRUE AND bd.dismissal_kind NOT IN ('run out', 'retired hurt') THEN 1 END) AS death_wickets,
    ROUND(SUM(bd.runs_total) / (COUNT(bd.delivery_id) / 6.0), 2) AS death_economy
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 15 AND 19
GROUP BY bd.bowler_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 120
ORDER BY death_wickets DESC, death_economy ASC
LIMIT 10;


-- Query 5: Career Highest Wicket-Takers
-- Business Use Case: Track overall league longevity records.
SELECT 
    p.player_id,
    p.player_name,
    pcs.matches_played,
    pcs.total_wickets,
    pcs.bowling_economy
FROM ipl.player_career_statistics pcs
JOIN ipl.players p ON pcs.player_id = p.player_id
ORDER BY pcs.total_wickets DESC
LIMIT 10;


-- Query 6: Best Bowling Strike Rate (Minimum 20 wickets)
-- Business Use Case: Find bowlers who take wickets quickly (lowest balls per wicket).
SELECT 
    p.player_id,
    p.player_name,
    pcs.total_wickets,
    pcs.total_balls_bowled,
    ROUND(pcs.total_balls_bowled::DECIMAL / NULLIF(pcs.total_wickets, 0), 2) AS balls_per_wicket
FROM ipl.player_career_statistics pcs
JOIN ipl.players p ON pcs.player_id = p.player_id
WHERE pcs.total_wickets >= 20
ORDER BY balls_per_wicket ASC
LIMIT 10;


-- Query 7: Bowling Style Dominance Index (Spin vs Pace)
-- Business Use Case: Compare style metrics (fast bowlers vs spinners) for team balanced strategy.
-- Optimization: Index on players(bowling_style).
SELECT 
    CASE 
        WHEN LOWER(p.bowling_style) LIKE '%spin%' OR LOWER(p.bowling_style) LIKE '%break%' OR LOWER(p.bowling_style) LIKE '%orthodox%' THEN 'Spin'
        WHEN LOWER(p.bowling_style) LIKE '%fast%' OR LOWER(p.bowling_style) LIKE '%medium%' OR LOWER(p.bowling_style) LIKE '%seam%' THEN 'Pace'
        ELSE 'Other/Unknown'
    END AS bowling_style_group,
    COUNT(DISTINCT bos.player_id) AS total_bowlers,
    SUM(bos.wickets_taken) AS total_wickets,
    ROUND(AVG(bos.economy), 2) AS average_economy,
    ROUND(SUM(bos.runs_conceded)::DECIMAL / NULLIF(SUM(bos.wickets_taken), 0), 2) AS average_runs_per_wicket
FROM ipl.bowling_statistics bos
JOIN ipl.players p ON bos.player_id = p.player_id
GROUP BY 1;


-- Query 8: Most 3-Wicket and 5-Wicket Hauls
-- Business Use Case: Find bowlers capable of tearing through batting lineups in individual matches.
SELECT 
    p.player_id,
    p.player_name,
    SUM(CASE WHEN bos.wickets_taken >= 3 AND bos.wickets_taken < 5 THEN 1 ELSE 0 END) AS three_wicket_hauls,
    SUM(CASE WHEN bos.wickets_taken >= 5 THEN 1 ELSE 0 END) AS five_wicket_hauls,
    SUM(bos.wickets_taken) AS total_wickets
FROM ipl.bowling_statistics bos
JOIN ipl.players p ON bos.player_id = p.player_id
GROUP BY p.player_id, p.player_name
HAVING SUM(CASE WHEN bos.wickets_taken >= 3 THEN 1 ELSE 0 END) > 0
ORDER BY five_wicket_hauls DESC, three_wicket_hauls DESC, total_wickets DESC
LIMIT 10;


-- Query 9: Bowlers with Most Maiden Overs
-- Business Use Case: Highlight bowlers who can build pressure by bowling dot ball overs.
SELECT 
    p.player_id,
    p.player_name,
    SUM(bos.maiden_overs) AS career_maiden_overs,
    SUM(bos.overs_bowled) AS career_overs
FROM ipl.bowling_statistics bos
JOIN ipl.players p ON bos.player_id = p.player_id
GROUP BY p.player_id, p.player_name
ORDER BY career_maiden_overs DESC, career_overs DESC
LIMIT 10;


-- Query 10: Bowler Match-winning Consistency Index
-- Business Use Case: Find bowlers who consistently keep their economy rates below the match average.
WITH match_avg_economy AS (
    SELECT 
        match_id,
        AVG(economy) AS avg_econ
    FROM ipl.bowling_statistics
    GROUP BY match_id
)
SELECT 
    p.player_id,
    p.player_name,
    COUNT(bos.match_id) AS total_innings_bowled,
    SUM(CASE WHEN bos.economy < mae.avg_econ THEN 1 ELSE 0 END) AS innings_below_avg_econ,
    ROUND(
        (SUM(CASE WHEN bos.economy < mae.avg_econ THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(bos.match_id)) * 100, 2
    ) AS pressure_choke_consistency_pct
FROM ipl.bowling_statistics bos
JOIN match_avg_economy mae ON bos.match_id = mae.match_id
JOIN ipl.players p ON bos.player_id = p.player_id
GROUP BY p.player_id, p.player_name
HAVING COUNT(bos.match_id) >= 15
ORDER BY pressure_choke_consistency_pct DESC
LIMIT 10;
