-- ============================================================================
-- IPL Analytics Platform: Venue Analytics
-- File: database/analytics/07_venue_analytics.sql
-- ============================================================================

-- Query 1: Venue Scoring Difficulty Index
-- Business Use Case: Categorize venues into batsman-friendly ("high scoring") vs bowler-friendly ("low scoring").
-- Optimization: Index on ball_by_ball_deliveries(match_id), matches(venue_id).
SELECT 
    v.venue_id,
    v.venue_name,
    c.city_name,
    COUNT(DISTINCT m.match_id) AS matches_hosted,
    ROUND(AVG(bd.runs_total) * 2, 2) AS avg_match_runs -- estimate for both innings
FROM ipl.venues v
JOIN ipl.cities c ON v.city_id = c.city_id
JOIN ipl.matches m ON v.venue_id = m.venue_id
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
GROUP BY v.venue_id, v.venue_name, c.city_name
HAVING COUNT(DISTINCT m.match_id) >= 5
ORDER BY avg_match_runs ASC; -- lowest average run score is highest difficulty


-- Query 2: Innings-wise scoring variations
-- Business Use Case: Formulate toss decision strategies based on whether 2nd innings scores drop significantly.
SELECT 
    venue_name,
    city_name,
    matches_played,
    avg_first_innings_score,
    avg_second_innings_score,
    ROUND((avg_first_innings_score - avg_second_innings_score), 2) AS innings_score_delta
FROM ipl.vw_venue_summary
WHERE matches_played >= 5
ORDER BY innings_score_delta DESC;


-- Query 3: Batting First vs Fielding First win percentage
-- Business Use Case: Quantify the chase bias at each venue (dew factor).
SELECT 
    venue_name,
    city_name,
    matches_played,
    won_batting_first,
    won_fielding_first,
    bat_first_win_percentage,
    ROUND(100.00 - bat_first_win_percentage, 2) AS chase_win_percentage
FROM ipl.vw_venue_summary
WHERE matches_played >= 5
ORDER BY chase_win_percentage DESC;


-- Query 4: Highest Match Score Recorded at each Venue
-- Business Use Case: Highlight venues known for high run scoring.
WITH innings_totals AS (
    SELECT 
        match_id,
        innings,
        SUM(runs_total) AS total
    FROM ipl.ball_by_ball_deliveries
    GROUP BY match_id, innings
),
venue_max AS (
    SELECT 
        m.venue_id,
        MAX(it.total) AS max_score
    FROM ipl.matches m
    JOIN innings_totals it ON m.match_id = it.match_id
    GROUP BY m.venue_id
)
SELECT 
    v.venue_name,
    c.city_name,
    vm.max_score AS record_innings_runs
FROM venue_max vm
JOIN ipl.venues v ON vm.venue_id = v.venue_id
JOIN ipl.cities c ON v.city_id = c.city_id
ORDER BY record_innings_runs DESC;


-- Query 5: Boundaries Frequency per Venue (Fours and Sixes per Match)
-- Business Use Case: Find venues with shorter boundaries that favor power hitters.
WITH boundaries AS (
    SELECT 
        m.venue_id,
        m.match_id,
        SUM(CASE WHEN bd.runs_batsman = 4 THEN 1 ELSE 0 END) AS fours,
        SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END) AS sixes
    FROM ipl.matches m
    JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
    GROUP BY m.venue_id, m.match_id
)
SELECT 
    v.venue_name,
    COUNT(b.match_id) AS matches,
    ROUND(AVG(b.fours), 1) AS avg_fours_per_match,
    ROUND(AVG(b.sixes), 1) AS avg_sixes_per_match,
    ROUND(AVG(b.fours + b.sixes), 1) AS avg_boundaries_per_match
FROM boundaries b
JOIN ipl.venues v ON b.venue_id = v.venue_id
GROUP BY v.venue_name
ORDER BY avg_boundaries_per_match DESC;


-- Query 6: Average Wickets Fallen per Match by Venue
-- Business Use Case: Identify venues with highly sporting pitches where wickets fall frequently.
WITH match_wickets AS (
    SELECT 
        m.venue_id,
        m.match_id,
        COUNT(CASE WHEN bd.is_wicket = TRUE THEN 1 END) AS wickets
    FROM ipl.matches m
    JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
    GROUP BY m.venue_id, m.match_id
)
SELECT 
    v.venue_name,
    COUNT(mw.match_id) AS matches_count,
    ROUND(AVG(mw.wickets), 2) AS avg_wickets_per_match
FROM match_wickets mw
JOIN ipl.venues v ON mw.venue_id = v.venue_id
GROUP BY v.venue_name
ORDER BY avg_wickets_per_match DESC;


-- Query 7: Home Advantage Index (Home Team Wins vs Neutral Wins)
-- Business Use Case: Measure if teams derive a massive benefit from customized pitches.
WITH home_outcomes AS (
    SELECT 
        m.venue_id,
        m.match_id,
        t.team_id AS home_team_id,
        CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END AS home_win,
        CASE WHEN m.winner_id <> t.team_id AND m.winner_id IS NOT NULL THEN 1 ELSE 0 END AS away_win
    FROM ipl.matches m
    JOIN ipl.teams t ON m.venue_id = t.home_venue_id AND (m.team_1_id = t.team_id OR m.team_2_id = t.team_id)
)
SELECT 
    v.venue_name,
    COUNT(ho.match_id) AS home_team_matches,
    SUM(ho.home_win) AS home_wins,
    SUM(ho.away_win) AS home_losses,
    ROUND((SUM(ho.home_win)::DECIMAL / COUNT(ho.match_id)) * 100, 2) AS home_ground_win_pct
FROM home_outcomes ho
JOIN ipl.venues v ON ho.venue_id = v.venue_id
GROUP BY v.venue_name
ORDER BY home_ground_win_pct DESC;


-- Query 8: Spin vs Pace Dominance by Venue
-- Business Use Case: Help franchises decide their playing XI selection (spinner-heavy vs pacer-heavy rosters).
WITH venue_wickets AS (
    SELECT 
        m.venue_id,
        CASE 
            WHEN LOWER(p.bowling_style) LIKE '%spin%' OR LOWER(p.bowling_style) LIKE '%break%' OR LOWER(p.bowling_style) LIKE '%orthodox%' THEN 'Spin'
            WHEN LOWER(p.bowling_style) LIKE '%fast%' OR LOWER(p.bowling_style) LIKE '%medium%' OR LOWER(p.bowling_style) LIKE '%seam%' THEN 'Pace'
            ELSE 'Other'
        END AS style_group,
        COUNT(bd.delivery_id) AS wickets
    FROM ipl.matches m
    JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id AND bd.is_wicket = TRUE AND bd.dismissal_kind NOT IN ('run out', 'retired hurt')
    JOIN ipl.players p ON bd.bowler_id = p.player_id
    GROUP BY m.venue_id, style_group
),
styled_pivoted AS (
    SELECT 
        venue_id,
        SUM(CASE WHEN style_group = 'Spin' THEN wickets ELSE 0 END) AS spin_wickets,
        SUM(CASE WHEN style_group = 'Pace' THEN wickets ELSE 0 END) AS pace_wickets,
        SUM(wickets) AS total_wickets
    FROM venue_wickets
    GROUP BY venue_id
)
SELECT 
    v.venue_name,
    sp.spin_wickets,
    sp.pace_wickets,
    ROUND((sp.spin_wickets::DECIMAL / NULLIF(sp.total_wickets, 0)) * 100, 2) AS spin_wicket_pct,
    ROUND((sp.pace_wickets::DECIMAL / NULLIF(sp.total_wickets, 0)) * 100, 2) AS pace_wicket_pct
FROM styled_pivoted sp
JOIN ipl.venues v ON sp.venue_id = v.venue_id
ORDER BY spin_wicket_pct DESC;


-- Query 9: Average Wickets by Venue and City (Using ROLLUP)
-- Business Use Case: General geographical pitch reports.
SELECT 
    c.city_name,
    v.venue_name,
    COUNT(m.match_id) AS matches_hosted
FROM ipl.venues v
JOIN ipl.cities c ON v.city_id = c.city_id
LEFT JOIN ipl.matches m ON v.venue_id = m.venue_id
GROUP BY ROLLUP(c.city_name, v.venue_name)
ORDER BY city_name NULLS LAST, venue_name NULLS LAST;


-- Query 10: Chasing Success under high humidity conditions
-- Business Use Case: Evaluate dew effect on fielding first (wet ball reduces bowling grip).
SELECT 
    v.venue_name,
    COUNT(m.match_id) AS humid_matches,
    SUM(CASE WHEN m.winner_id = m.team_2_id THEN 1 ELSE 0 END) AS chase_wins,
    ROUND(
        (SUM(CASE WHEN m.winner_id = m.team_2_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(m.match_id)) * 100, 2
    ) AS chase_win_pct_humid
FROM ipl.matches m
JOIN ipl.venues v ON m.venue_id = v.venue_id
JOIN ipl.weather_conditions wc ON m.match_id = wc.match_id
-- Filter humid evening games (humidity > 70%)
WHERE wc.humidity_percent > 70
GROUP BY v.venue_name
ORDER BY chase_win_pct_humid DESC;
