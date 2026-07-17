-- ============================================================================
-- IPL Analytics Platform: Captain Analytics
-- File: database/analytics/06_captain_analytics.sql
-- ============================================================================

-- Query 1: Best Captains by Win Percentage (Minimum 20 matches)
-- Business Use Case: Establish the most tactically successful leaders.
-- Optimization: Index on captains(player_id), matches(winner_id).
SELECT 
    captain_player_id,
    captain_name,
    matches_captained,
    matches_won,
    win_percentage
FROM ipl.vw_captain_statistics
WHERE matches_captained >= 20
ORDER BY win_percentage DESC
LIMIT 10;


-- Query 2: Captain Toss Decisions Success Rate
-- Business Use Case: Evaluate if a captain's tactical toss decision leads to wins.
-- Optimization: Index on toss_details(toss_decision, toss_winner_id), matches(winner_id).
WITH captain_toss_matches AS (
    SELECT 
        cap.player_id AS captain_id,
        p.player_name AS captain_name,
        cap.team_id,
        td.toss_decision,
        COUNT(m.match_id) AS toss_won_count,
        SUM(CASE WHEN m.winner_id = cap.team_id THEN 1 ELSE 0 END) AS match_won_count
    FROM ipl.captains cap
    JOIN ipl.players p ON cap.player_id = p.player_id
    JOIN ipl.matches m ON m.season_id = cap.season_id AND (m.team_1_id = cap.team_id OR m.team_2_id = cap.team_id)
    JOIN ipl.toss_details td ON m.match_id = td.match_id AND td.toss_winner_id = cap.team_id
    GROUP BY cap.player_id, p.player_name, cap.team_id, td.toss_decision
)
SELECT 
    captain_name,
    toss_decision,
    toss_won_count,
    match_won_count,
    ROUND((match_won_count::NUMERIC / toss_won_count) * 100, 2) AS win_pct_after_toss_win
FROM captain_toss_matches
ORDER BY win_pct_after_toss_win DESC;


-- Query 3: Home Ground Dominance under Captains
-- Business Use Case: Determine if a captain can defend their home turf.
WITH captain_home_games AS (
    SELECT 
        cap.player_id AS captain_id,
        p.player_name AS captain_name,
        cap.team_id,
        t.home_venue_id,
        COUNT(m.match_id) AS home_matches,
        SUM(CASE WHEN m.winner_id = cap.team_id THEN 1 ELSE 0 END) AS home_wins
    FROM ipl.captains cap
    JOIN ipl.players p ON cap.player_id = p.player_id
    JOIN ipl.teams t ON cap.team_id = t.team_id
    JOIN ipl.matches m ON m.season_id = cap.season_id AND m.venue_id = t.home_venue_id AND (m.team_1_id = cap.team_id OR m.team_2_id = cap.team_id)
    GROUP BY cap.player_id, p.player_name, cap.team_id, t.home_venue_id
)
SELECT 
    captain_name,
    home_matches,
    home_wins,
    ROUND((home_wins::NUMERIC / home_matches) * 100, 2) AS home_win_pct
FROM captain_home_games
WHERE home_matches >= 10
ORDER BY home_win_pct DESC;


-- Query 4: Captain Performance in steep chases (Chasing targets >= 180 runs)
-- Business Use Case: Highlight leaders who maintain calmness under steep pressure runs chases.
WITH targets AS (
    SELECT match_id, SUM(runs_total) + 1 AS target
    FROM ipl.ball_by_ball_deliveries
    WHERE innings = 1
    GROUP BY match_id
),
captain_chases AS (
    SELECT 
        cap.player_id AS captain_id,
        p.player_name AS captain_name,
        cap.team_id,
        COUNT(m.match_id) AS steep_chases,
        SUM(CASE WHEN m.winner_id = cap.team_id THEN 1 ELSE 0 END) AS wins
    FROM ipl.captains cap
    JOIN ipl.players p ON cap.player_id = p.player_id
    JOIN ipl.matches m ON m.season_id = cap.season_id AND m.team_2_id = cap.team_id
    JOIN targets t ON m.match_id = t.match_id AND t.target >= 180
    GROUP BY cap.player_id, p.player_name, cap.team_id
)
SELECT 
    captain_name,
    steep_chases,
    wins AS steep_chase_wins,
    ROUND((wins::NUMERIC / steep_chases) * 100, 2) AS chase_win_pct
FROM captain_chases
ORDER BY chase_win_pct DESC;


-- Query 5: Captain Runs Contribution vs Win Rate
-- Business Use Case: Identify if captain's own form directly correlates with team success.
WITH captain_batting AS (
    SELECT 
        cap.player_id,
        cap.season_id,
        AVG(bs.runs_scored) AS avg_runs,
        AVG(bs.strike_rate) AS avg_sr
    FROM ipl.captains cap
    JOIN ipl.matches m ON m.season_id = cap.season_id AND (m.team_1_id = cap.team_id OR m.team_2_id = cap.team_id)
    JOIN ipl.batting_statistics bs ON cap.player_id = bs.player_id AND m.match_id = bs.match_id
    GROUP BY cap.player_id, cap.season_id
)
SELECT 
    cs.captain_name,
    cs.season_id,
    cs.win_percentage,
    ROUND(cb.avg_runs, 2) AS captain_avg_runs,
    ROUND(cb.avg_sr, 2) AS captain_avg_sr
FROM ipl.vw_captain_statistics cs
JOIN captain_batting cb ON cs.captain_player_id = cb.player_id AND cs.season_id = cb.season_id
ORDER BY win_percentage DESC, captain_avg_runs DESC;


-- Query 6: Toss Luck vs Success Rate
-- Business Use Case: Determine if a captain is "lucky" (wins tosses) and whether that drives success.
WITH captain_toss_luck AS (
    SELECT 
        cap.player_id AS captain_id,
        p.player_name AS captain_name,
        COUNT(m.match_id) AS matches,
        SUM(CASE WHEN td.toss_winner_id = cap.team_id THEN 1 ELSE 0 END) AS tosses_won,
        SUM(CASE WHEN m.winner_id = cap.team_id THEN 1 ELSE 0 END) AS matches_won
    FROM ipl.captains cap
    JOIN ipl.players p ON cap.player_id = p.player_id
    JOIN ipl.matches m ON m.season_id = cap.season_id AND (m.team_1_id = cap.team_id OR m.team_2_id = cap.team_id)
    LEFT JOIN ipl.toss_details td ON m.match_id = td.match_id
    GROUP BY cap.player_id, p.player_name
)
SELECT 
    captain_name,
    matches AS games_captained,
    ROUND((tosses_won::NUMERIC / matches) * 100, 2) AS toss_win_pct,
    ROUND((matches_won::NUMERIC / matches) * 100, 2) AS match_win_pct
FROM captain_toss_luck
WHERE matches >= 15
ORDER BY toss_win_pct DESC;


-- Query 7: Captain Standings YoY performance delta (Using Window functions)
-- Business Use Case: Highlight if a captain's efficacy is increasing or decreasing over seasons.
SELECT 
    captain_name,
    season_id,
    team_name,
    win_percentage,
    ROUND(win_percentage - COALESCE(LAG(win_percentage) OVER (PARTITION BY captain_player_id ORDER BY season_id), win_percentage), 2) AS yoy_win_pct_change
FROM ipl.vw_captain_statistics
ORDER BY captain_name, season_id;


-- Query 8: Longest Active Captaincy tenures
-- Business Use Case: Measure structural team stability.
SELECT 
    p.player_name AS captain_name,
    t.team_name,
    COUNT(DISTINCT cap.season_id) AS seasons_captained,
    MIN(cap.season_id) AS first_season,
    MAX(cap.season_id) AS last_season
FROM ipl.captains cap
JOIN ipl.players p ON cap.player_id = p.player_id
JOIN ipl.teams t ON cap.team_id = t.team_id
GROUP BY p.player_name, t.team_name
ORDER BY seasons_captained DESC;


-- Query 9: Captain defensive bowling form under pressure (Defending low scores <= 140)
-- Business Use Case: Highlight tactical defensive captains who successfully throttle chases.
WITH low_scores AS (
    SELECT match_id, SUM(runs_total) AS first_innings_total
    FROM ipl.ball_by_ball_deliveries
    WHERE innings = 1
    GROUP BY match_id
    HAVING SUM(runs_total) <= 140
)
SELECT 
    p.player_name AS captain_name,
    COUNT(m.match_id) AS low_scores_defended,
    SUM(CASE WHEN m.winner_id = cap.team_id THEN 1 ELSE 0 END) AS won_defending,
    ROUND(
        (SUM(CASE WHEN m.winner_id = cap.team_id THEN 1 ELSE 0 END)::NUMERIC / 
         NULLIF(COUNT(m.match_id), 0)) * 100, 2
    ) AS low_score_defense_success_pct
FROM ipl.captains cap
JOIN ipl.players p ON cap.player_id = p.player_id
JOIN ipl.matches m ON m.season_id = cap.season_id AND m.team_1_id = cap.team_id
JOIN low_scores ls ON m.match_id = ls.match_id
GROUP BY p.player_name
ORDER BY low_score_defense_success_pct DESC NULLS LAST;


-- Query 10: Captains and Team Standings summary (CUBE grouping)
-- Business Use Case: Subtotal captaincy records across seasons and franchises.
SELECT 
    p.player_name AS captain_name,
    t.team_abbr,
    COUNT(m.match_id) AS matches_captained
FROM ipl.captains cap
JOIN ipl.players p ON cap.player_id = p.player_id
JOIN ipl.teams t ON cap.team_id = t.team_id
JOIN ipl.matches m ON m.season_id = cap.season_id AND (m.team_1_id = t.team_id OR m.team_2_id = t.team_id)
GROUP BY CUBE(p.player_name, t.team_abbr)
ORDER BY matches_captained DESC;
