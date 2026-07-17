-- ============================================================================
-- IPL Analytics Platform Views
-- Virtual database views for reporting, metrics, and BI dashboards.
-- ============================================================================

-- 1. Player Career View
CREATE OR REPLACE VIEW ipl.vw_player_career AS
SELECT 
    p.player_id,
    p.player_name,
    c.country_name,
    COALESCE(pcs.matches_played, 0) AS matches_played,
    COALESCE(pcs.total_runs, 0) AS total_runs,
    COALESCE(pcs.total_balls_faced, 0) AS total_balls_faced,
    COALESCE(pcs.batting_average, 0.00) AS batting_average,
    COALESCE(pcs.batting_strike_rate, 0.00) AS batting_strike_rate,
    COALESCE(pcs.total_wickets, 0) AS total_wickets,
    COALESCE(pcs.total_runs_conceded, 0) AS total_runs_conceded,
    COALESCE(pcs.total_balls_bowled, 0) AS total_balls_bowled,
    COALESCE(pcs.bowling_average, 0.00) AS bowling_average,
    COALESCE(pcs.bowling_economy, 0.00) AS bowling_economy,
    COALESCE(pcs.catches_taken, 0) AS catches_taken,
    COALESCE(pcs.stumpings_made, 0) AS stumpings_made
FROM ipl.players p
JOIN ipl.countries c ON p.country_id = c.country_id
LEFT JOIN ipl.player_career_statistics pcs ON p.player_id = pcs.player_id;

-- 2. Team Performance View
CREATE OR REPLACE VIEW ipl.vw_team_performance AS
SELECT 
    t.team_id,
    t.team_name,
    t.team_abbr,
    ts.season_id,
    COALESCE(ts.matches_played, 0) AS matches_played,
    COALESCE(ts.matches_won, 0) AS matches_won,
    COALESCE(ts.matches_lost, 0) AS matches_lost,
    COALESCE(ts.points, 0) AS points,
    COALESCE(ts.net_run_rate, 0.000) AS net_run_rate,
    CASE 
        WHEN COALESCE(ts.matches_played, 0) > 0 
        THEN ROUND((ts.matches_won::NUMERIC / ts.matches_played::NUMERIC) * 100, 2)
        ELSE 0.00
    END AS win_percentage
FROM ipl.teams t
JOIN ipl.team_statistics ts ON t.team_id = ts.team_id;

-- 3. Venue Summary View
CREATE OR REPLACE VIEW ipl.vw_venue_summary AS
SELECT 
    v.venue_id,
    v.venue_name,
    c.city_name,
    COALESCE(vs.matches_played, 0) AS matches_played,
    COALESCE(vs.avg_first_innings_score, 0.0) AS avg_first_innings_score,
    COALESCE(vs.avg_second_innings_score, 0.0) AS avg_second_innings_score,
    COALESCE(vs.won_batting_first, 0) AS won_batting_first,
    COALESCE(vs.won_fielding_first, 0) AS won_fielding_first,
    CASE 
        WHEN COALESCE(vs.matches_played, 0) > 0 
        THEN ROUND((vs.won_batting_first::NUMERIC / vs.matches_played::NUMERIC) * 100, 2)
        ELSE 0.00
    END AS bat_first_win_percentage
FROM ipl.venues v
JOIN ipl.cities c ON v.city_id = c.city_id
LEFT JOIN ipl.venue_statistics vs ON v.venue_id = vs.venue_id;

-- 4. Season Summary View
CREATE OR REPLACE VIEW ipl.vw_season_summary AS
SELECT 
    s.season_id,
    s.start_date,
    s.end_date,
    t.team_name AS winner_team,
    (SELECT COUNT(*) FROM ipl.matches m WHERE m.season_id = s.season_id) AS total_matches,
    (SELECT SUM(runs_total) FROM ipl.ball_by_ball_deliveries bd 
     JOIN ipl.matches m ON bd.match_id = m.match_id WHERE m.season_id = s.season_id) AS total_runs_scored,
    (SELECT COUNT(*) FROM ipl.ball_by_ball_deliveries bd 
     JOIN ipl.matches m ON bd.match_id = m.match_id WHERE m.season_id = s.season_id AND bd.is_wicket = TRUE) AS total_wickets_taken
FROM ipl.seasons s
LEFT JOIN ipl.teams t ON s.winner_team_id = t.team_id;

-- 5. Captain Statistics View
CREATE OR REPLACE VIEW ipl.vw_captain_statistics AS
SELECT 
    p.player_id AS captain_player_id,
    p.player_name AS captain_name,
    t.team_id,
    t.team_name,
    COUNT(m.match_id) AS matches_captained,
    SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END) AS matches_won,
    SUM(CASE WHEN m.winner_id <> t.team_id AND m.winner_id IS NOT NULL THEN 1 ELSE 0 END) AS matches_lost,
    ROUND(
        (SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END)::NUMERIC / 
         NULLIF(COUNT(m.match_id), 0)::NUMERIC) * 100, 2
    ) AS win_percentage
FROM ipl.captains cap
JOIN ipl.players p ON cap.player_id = p.player_id
JOIN ipl.teams t ON cap.team_id = t.team_id
JOIN ipl.matches m ON m.season_id = cap.season_id AND (m.team_1_id = t.team_id OR m.team_2_id = t.team_id)
GROUP BY p.player_id, p.player_name, t.team_id, t.team_name;

-- 6. Fantasy Leaderboard View
CREATE OR REPLACE VIEW ipl.vw_fantasy_leaderboard AS
SELECT 
    p.player_id,
    p.player_name,
    m.season_id,
    t.team_abbr AS team,
    SUM(fs.points) AS total_fantasy_points,
    RANK() OVER (PARTITION BY m.season_id ORDER BY SUM(fs.points) DESC) AS season_rank
FROM ipl.fantasy_scores fs
JOIN ipl.players p ON fs.player_id = p.player_id
JOIN ipl.matches m ON fs.match_id = m.match_id
-- join to player match stats to resolve team abbreviation at the time
LEFT JOIN ipl.player_match_statistics pms ON pms.player_id = p.player_id AND pms.match_id = m.match_id
LEFT JOIN ipl.teams t ON pms.team_id = t.team_id
GROUP BY p.player_id, p.player_name, m.season_id, t.team_abbr;
