-- ============================================================================
-- IPL Analytics Platform: Business KPIs Layer
-- File: database/analytics/14_business_kpis.sql
-- ============================================================================

-- Query 1: Executive KPI - Platform General Metrics
-- Business Use Case: High-level overview of the IPL database size and historical data.
SELECT 
    (SELECT COUNT(*) FROM ipl.matches) AS total_matches_recorded,
    (SELECT COUNT(*) FROM ipl.teams) AS total_franchises,
    (SELECT COUNT(*) FROM ipl.players) AS total_players_registered,
    (SELECT SUM(runs_total) FROM ipl.ball_by_ball_deliveries) AS total_runs_scored_all_time,
    (SELECT COUNT(*) FROM ipl.ball_by_ball_deliveries WHERE is_wicket = TRUE) AS total_wickets_taken_all_time;


-- Query 2: Player KPI - League Batting Benchmarks
-- Business Use Case: Establish baseline metrics for evaluating batsmen values.
SELECT 
    COUNT(player_id) AS qualified_batsmen,
    ROUND(AVG(total_runs), 2) AS average_career_runs,
    ROUND(AVG(batting_average), 2) AS league_batting_avg_benchmark,
    ROUND(AVG(batting_strike_rate), 2) AS league_batting_sr_benchmark
FROM ipl.player_career_statistics
WHERE matches_played >= 10;


-- Query 3: Player KPI - League Bowling Benchmarks
-- Business Use Case: Establish baseline metrics for evaluating bowlers values.
SELECT 
    COUNT(player_id) AS qualified_bowlers,
    ROUND(AVG(total_wickets), 2) AS average_career_wickets,
    ROUND(AVG(bowling_average), 2) AS league_bowling_avg_benchmark,
    ROUND(AVG(bowling_economy), 2) AS league_bowling_econ_benchmark
FROM ipl.player_career_statistics
WHERE total_balls_bowled >= 120;


-- Query 4: Team KPI - Overall Win Margins Summary
-- Business Use Case: Compare dominant wins metrics across teams.
SELECT 
    t.team_name,
    COUNT(m.match_id) AS total_wins,
    ROUND(AVG(CASE WHEN m.result_type = 'runs' THEN m.win_margin END), 1) AS average_runs_win_margin,
    ROUND(AVG(CASE WHEN m.result_type = 'wickets' THEN m.win_margin END), 1) AS average_wickets_win_margin
FROM ipl.matches m
JOIN ipl.teams t ON m.winner_id = t.team_id
GROUP BY t.team_name
ORDER BY total_wins DESC;


-- Query 5: Team KPI - Chase wins ratio under high scores
-- Business Use Case: Quantify which teams are elite chasing units when facing targets >= 160.
WITH targets AS (
    SELECT match_id, SUM(runs_total) + 1 AS target
    FROM ipl.ball_by_ball_deliveries
    WHERE innings = 1
    GROUP BY match_id
)
SELECT 
    t.team_name,
    COUNT(m.match_id) AS steep_chases_played,
    SUM(CASE WHEN m.winner_id = m.team_2_id THEN 1 ELSE 0 END) AS wins,
    ROUND(
        (SUM(CASE WHEN m.winner_id = m.team_2_id THEN 1 ELSE 0 END)::DECIMAL / 
         COUNT(m.match_id)) * 100, 2
    ) AS steep_chase_success_pct
FROM ipl.matches m
JOIN targets tg ON m.match_id = tg.match_id
JOIN ipl.teams t ON m.team_2_id = t.team_id
WHERE tg.target >= 160
GROUP BY t.team_name
ORDER BY steep_chase_success_pct DESC;


-- Query 6: Venue KPI - High Score Defend Success Rate
-- Business Use Case: Provide insights on safe first innings targets for captains at different venues.
WITH scores AS (
    SELECT match_id, SUM(runs_total) AS total
    FROM ipl.ball_by_ball_deliveries
    WHERE innings = 1
    GROUP BY match_id
)
SELECT 
    v.venue_name,
    COUNT(m.match_id) AS high_score_games,
    SUM(CASE WHEN m.winner_id = m.team_1_id THEN 1 ELSE 0 END) AS defended_wins,
    ROUND(
        (SUM(CASE WHEN m.winner_id = m.team_1_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(m.match_id)) * 100, 2
    ) AS defense_pct
FROM ipl.matches m
JOIN ipl.venues v ON m.venue_id = v.venue_id
JOIN scores s ON m.match_id = s.match_id
-- Filter games where 1st innings total >= 170
WHERE s.total >= 170
GROUP BY v.venue_name
ORDER BY defense_pct DESC;


-- Query 7: Season KPI - Competition Balance Index (Standard Deviation of points)
-- Business Use Case: Measure structural parity across seasons (lower SD indicates a more competitive, balanced season).
SELECT 
    season_id,
    COUNT(DISTINCT team_id) AS total_teams,
    ROUND(STDDEV(points), 2) AS standings_standard_deviation,
    MIN(points) AS lowest_points,
    MAX(points) AS highest_points
FROM ipl.team_statistics
GROUP BY season_id
ORDER BY season_id DESC;


-- Query 8: Season KPI - Boundaries frequency YoY
-- Business Use Case: Show overall game pacing transitions for broadcasting executives.
SELECT 
    m.season_id,
    ROUND(SUM(CASE WHEN bd.runs_batsman = 4 THEN 1 ELSE 0 END)::DECIMAL / COUNT(DISTINCT m.match_id), 1) AS fours_per_match_benchmark,
    ROUND(SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END)::DECIMAL / COUNT(DISTINCT m.match_id), 1) AS sixes_per_match_benchmark
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
GROUP BY m.season_id
ORDER BY m.season_id DESC;


-- Query 9: Fantasy KPI - Average points per match per role
-- Business Use Case: Spot which player roles generally produce the highest fantasy yield.
SELECT 
    pr.role_name,
    COUNT(fs.player_id) AS entries,
    ROUND(AVG(fs.points), 2) AS average_fantasy_points
FROM ipl.fantasy_scores fs
JOIN ipl.player_match_statistics pms ON fs.player_id = pms.player_id AND fs.match_id = pms.match_id
JOIN ipl.player_roles pr ON pms.role_id = pr.role_id
GROUP BY pr.role_name
ORDER BY average_fantasy_points DESC;


-- Query 10: Fantasy KPI - ROI Tier Classification (Fantasy Points per Million spent)
-- Business Use Case: Build auction bidding profiles (Tier 1: High Return, Tier 4: Poor Return).
WITH player_roi AS (
    SELECT 
        fs.player_id,
        p.player_name,
        SUM(fs.points) AS total_points,
        ah.price_in_crores
    FROM ipl.fantasy_scores fs
    JOIN ipl.players p ON fs.player_id = p.player_id
    JOIN ipl.matches m ON fs.match_id = m.match_id
    JOIN ipl.player_auction_history ah ON fs.player_id = ah.player_id AND m.season_id = ah.season_id
    WHERE ah.price_in_crores > 0.0
    GROUP BY fs.player_id, p.player_name, ah.price_in_crores
)
SELECT 
    player_name,
    total_points,
    price_in_crores,
    ROUND(total_points / price_in_crores, 2) AS roi_points_per_crore,
    NTILE(4) OVER (ORDER BY (total_points / price_in_crores) DESC) AS roi_tier
FROM player_roi;
