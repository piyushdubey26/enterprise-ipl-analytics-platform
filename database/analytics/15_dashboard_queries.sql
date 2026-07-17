-- ============================================================================
-- IPL Analytics Platform: Dashboard BI Queries
-- File: database/analytics/15_dashboard_queries.sql
-- ============================================================================

-- Query 1: Widget - Seasonal Standings Table
-- Business Use Case: Feed points standings leaderboard widget in BI tool.
-- Optimization: Index on team_statistics(season_id).
SELECT 
    team_name,
    team_abbr,
    matches_played,
    matches_won,
    matches_lost,
    points,
    net_run_rate,
    win_percentage
FROM ipl.vw_team_performance
WHERE season_id = :season_id
ORDER BY points DESC, net_run_rate DESC;


-- Query 2: Widget - Orange Cap Leaderboard (Top 10)
-- Business Use Case: Feed top seasonal run scorers widget.
-- Optimization: Index on batting_statistics(match_id), matches(season_id).
SELECT 
    p.player_name,
    t.team_abbr,
    SUM(bs.runs_scored) AS total_runs,
    AVG(bs.strike_rate) AS avg_strike_rate
FROM ipl.batting_statistics bs
JOIN ipl.players p ON bs.player_id = p.player_id
JOIN ipl.matches m ON bs.match_id = m.match_id
JOIN ipl.player_match_statistics pms ON bs.player_id = pms.player_id AND bs.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
WHERE m.season_id = :season_id
GROUP BY p.player_name, t.team_abbr
ORDER BY total_runs DESC
LIMIT 10;


-- Query 3: Widget - Purple Cap Leaderboard (Top 10)
-- Business Use Case: Feed top seasonal wicket takers widget.
SELECT 
    p.player_name,
    t.team_abbr,
    SUM(bos.wickets_taken) AS total_wickets,
    ROUND(AVG(bos.economy), 2) AS avg_economy
FROM ipl.bowling_statistics bos
JOIN ipl.players p ON bos.player_id = p.player_id
JOIN ipl.matches m ON bos.match_id = m.match_id
JOIN ipl.player_match_statistics pms ON bos.player_id = pms.player_id AND bos.match_id = pms.match_id
JOIN ipl.teams t ON pms.team_id = t.team_id
WHERE m.season_id = :season_id
GROUP BY p.player_name, t.team_abbr
ORDER BY total_wickets DESC
LIMIT 10;


-- Query 4: Widget - Venue Overview Cards
-- Business Use Case: Feed stadium cards overview list.
SELECT 
    venue_name,
    city_name,
    matches_played,
    avg_first_innings_score,
    avg_second_innings_score,
    bat_first_win_percentage
FROM ipl.vw_venue_summary
ORDER BY matches_played DESC;


-- Query 5: Widget - Player Career Profile Card
-- Business Use Case: Retrieve comprehensive player profile in one index-lookup query.
-- Optimization: Primary key lookup.
SELECT 
    player_name,
    country_name,
    matches_played,
    total_runs,
    batting_average,
    batting_strike_rate,
    total_wickets,
    bowling_economy,
    catches_taken
FROM ipl.vw_player_career
WHERE player_id = :player_id;


-- Query 6: Widget - Recent Matches Log
-- Business Use Case: Feed scrollable matches log dashboard view.
-- Optimization: Index on matches(match_date DESC).
SELECT 
    m.match_id,
    m.match_date,
    t1.team_abbr AS team_a,
    t2.team_abbr AS team_b,
    win.team_abbr AS winner,
    m.result_type,
    m.win_margin,
    v.venue_name
FROM ipl.matches m
JOIN ipl.teams t1 ON m.team_1_id = t1.team_id
JOIN ipl.teams t2 ON m.team_2_id = t2.team_id
LEFT JOIN ipl.teams win ON m.winner_id = win.team_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
ORDER BY m.match_date DESC, m.match_id DESC
LIMIT 10;


-- Query 7: Chart Feed - Toss decisions distribution
-- Business Use Case: Feed pie chart displaying toss decisions outcomes.
SELECT 
    td.toss_decision,
    COUNT(m.match_id) AS total_decisions,
    SUM(CASE WHEN m.winner_id = td.toss_winner_id THEN 1 ELSE 0 END) AS match_won_by_toss_winner
FROM ipl.matches m
JOIN ipl.toss_details td ON m.match_id = td.match_id
WHERE m.season_id = :season_id
GROUP BY td.toss_decision;


-- Query 8: Widget - Head-to-Head Rivals Comparison
-- Business Use Case: Compare records dynamically when two teams are selected.
SELECT 
    team_name AS team,
    COUNT(m.match_id) AS matches_played,
    SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END) AS won
FROM ipl.matches m
CROSS JOIN ipl.teams t
WHERE (m.team_1_id = t.team_id OR m.team_2_id = t.team_id)
  AND (m.team_1_id = :team_a_id AND m.team_2_id = :team_b_id OR m.team_1_id = :team_b_id AND m.team_2_id = :team_a_id)
  AND t.team_id IN (:team_a_id, :team_b_id)
GROUP BY team_name, t.team_id;


-- Query 9: Chart Feed - Seasonal boundary progression line chart
-- Business Use Case: Feed seasonal progression trends chart.
SELECT 
    m.season_id,
    ROUND(SUM(CASE WHEN bd.runs_batsman = 4 THEN 1 ELSE 0 END)::DECIMAL / COUNT(DISTINCT m.match_id), 1) AS avg_fours,
    ROUND(SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END)::DECIMAL / COUNT(DISTINCT m.match_id), 1) AS avg_sixes
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
GROUP BY m.season_id
ORDER BY m.season_id ASC;


-- Query 10: Widget - Seasonal Fantasy Points leaderboards
-- Business Use Case: Feed fantasy leaders table widget in BI UI.
SELECT 
    player_name,
    team,
    total_fantasy_points
FROM ipl.vw_fantasy_leaderboard
WHERE season_id = :season_id AND season_rank <= 10
ORDER BY total_fantasy_points DESC;
