-- ============================================================================
-- IPL Analytics Platform: Fantasy Analytics
-- File: database/analytics/13_fantasy_analytics.sql
-- ============================================================================

-- Query 1: Top Career Fantasy Scorers (Total Points & Average)
-- Business Use Case: Core asset identification for fantasy drafts.
-- Optimization: Index on fantasy_scores(player_id, points).
SELECT 
    fs.player_id,
    p.player_name,
    COUNT(fs.match_id) AS matches,
    SUM(fs.points) AS total_points,
    ROUND(AVG(fs.points), 2) AS average_points_per_match
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
GROUP BY fs.player_id, p.player_name
HAVING COUNT(fs.match_id) >= 20
ORDER BY total_points DESC
LIMIT 10;


-- Query 2: Top Fantasy Scorers by Season
-- Business Use Case: Track seasonal MVPs.
SELECT 
    season_id,
    player_name,
    total_fantasy_points
FROM ipl.vw_fantasy_leaderboard
WHERE season_rank <= 3
ORDER BY season_id DESC, season_rank;


-- Query 3: Top Value Pick Players (Fantasy Points / Auction Price ratio)
-- Business Use Case: Identify undervalued players at auctions (highest points per crore spent).
-- Optimization: Index on player_auction_history(player_id).
WITH player_value AS (
    SELECT 
        fs.player_id,
        p.player_name,
        SUM(fs.points) AS total_points,
        ah.price_in_crores,
        ah.season_id
    FROM ipl.fantasy_scores fs
    JOIN ipl.players p ON fs.player_id = p.player_id
    JOIN ipl.matches m ON fs.match_id = m.match_id
    -- Join to auction history of that season
    JOIN ipl.player_auction_history ah ON fs.player_id = ah.player_id AND m.season_id = ah.season_id
    WHERE ah.price_in_crores > 0.0
    GROUP BY fs.player_id, p.player_name, ah.price_in_crores, ah.season_id
)
SELECT 
    season_id,
    player_name,
    total_points,
    price_in_crores,
    ROUND(total_points / price_in_crores, 2) AS points_per_crore
FROM player_value
ORDER BY points_per_crore DESC
LIMIT 10;


-- Query 4: Match-level Top Fantasy Points (Single game records)
-- Business Use Case: Highlight extreme individual match performances.
SELECT 
    fs.match_id,
    m.match_date,
    p.player_name,
    t.team_name,
    fs.points AS single_match_points
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.matches m ON fs.match_id = m.match_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
ORDER BY fs.points DESC
LIMIT 10;


-- Query 5: Wicketkeeper Fantasy Leaderboard
-- Business Use Case: Segment keepers by scoring potential.
SELECT 
    fs.player_id,
    p.player_name,
    SUM(fs.points) AS total_points,
    AVG(fs.points) AS avg_points
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
WHERE pr.role_name = 'Wicketkeeper'
GROUP BY fs.player_id, p.player_name
ORDER BY total_points DESC
LIMIT 10;


-- Query 6: All-Rounder Fantasy Leaderboard
-- Business Use Case: Segment all-rounders by fantasy scoring.
SELECT 
    fs.player_id,
    p.player_name,
    SUM(fs.points) AS total_points,
    AVG(fs.points) AS avg_points
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
WHERE pr.role_name = 'All-Rounder'
GROUP BY fs.player_id, p.player_name
ORDER BY total_points DESC
LIMIT 10;


-- Query 7: Fantasy Score Consistency Index
-- Business Use Case: Find reliable picks (highest percentage of matches scoring >= 40 points).
SELECT 
    fs.player_id,
    p.player_name,
    COUNT(fs.match_id) AS matches,
    SUM(CASE WHEN fs.points >= 40 THEN 1 ELSE 0 END) AS high_score_games,
    ROUND(
        (SUM(CASE WHEN fs.points >= 40 THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(fs.match_id)) * 100, 2
    ) AS reliability_pct
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
GROUP BY fs.player_id, p.player_name
HAVING COUNT(fs.match_id) >= 15
ORDER BY reliability_pct DESC, matches DESC
LIMIT 10;


-- Query 8: Team-wise Average Fantasy Points
-- Business Use Case: Identify dominant fantasy franchises.
SELECT 
    t.team_name,
    COUNT(fs.match_id) AS total_entries,
    SUM(fs.points) AS total_team_points,
    ROUND(AVG(fs.points), 2) AS average_points_per_player_match
FROM ipl.fantasy_scores fs
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
GROUP BY t.team_name
ORDER BY average_points_per_player_match DESC;


-- Query 9: Fantasy contributions grouped by season and team (ROLLUP)
-- Business Use Case: Aggregated reporting of seasonal franchise strengths.
SELECT 
    m.season_id,
    t.team_abbr,
    SUM(fs.points) AS total_season_fantasy_points
FROM ipl.fantasy_scores fs
JOIN ipl.matches m ON fs.match_id = m.match_id
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
GROUP BY ROLLUP(m.season_id, t.team_abbr)
ORDER BY m.season_id NULLS LAST, total_season_fantasy_points DESC NULLS LAST;


-- Query 10: Fantasy performance relative to peers in match (Percentile rank)
-- Business Use Case: Evaluate a player's dominance relative to other players in the same match.
SELECT 
    fs.match_id,
    p.player_name,
    fs.points,
    ROUND(
        (PERCENT_RANK() OVER (PARTITION BY fs.match_id ORDER BY fs.points DESC))::NUMERIC * 100, 2
    ) AS percentile_rank_in_match
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
ORDER BY fs.match_id, fs.points DESC
LIMIT 50;
