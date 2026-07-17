-- ============================================================================
-- IPL Analytics Platform: Team Analytics
-- File: database/analytics/02_team_analytics.sql
-- ============================================================================

-- Query 1: Home vs Away Performance Analysis
-- Business Use Case: Evaluate if a team is highly dependent on home ground conditions.
-- Optimization: Index on teams(home_venue_id), matches(venue_id).
WITH match_results AS (
    SELECT 
        m.match_id,
        m.season_id,
        t.team_id,
        t.team_name,
        -- Check if match was played at the team's home venue
        CASE WHEN m.venue_id = t.home_venue_id THEN 'Home' ELSE 'Away' END AS location,
        CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END AS won
    FROM ipl.matches m
    CROSS JOIN ipl.teams t
    WHERE m.team_1_id = t.team_id OR m.team_2_id = t.team_id
)
SELECT 
    team_name,
    location,
    COUNT(match_id) AS matches_played,
    SUM(won) AS matches_won,
    ROUND((SUM(won)::NUMERIC / COUNT(match_id)) * 100, 2) AS win_pct
FROM match_results
GROUP BY team_name, location
ORDER BY team_name, location DESC;


-- Query 2: Toss Winner vs Match Winner Correlation
-- Business Use Case: Evaluate if toss wins have a significant outcome advantage for teams.
-- Optimization: Index on toss_details(toss_winner_id), matches(winner_id).
SELECT 
    t.team_id,
    t.team_name,
    COUNT(m.match_id) AS total_matches,
    SUM(CASE WHEN td.toss_winner_id = t.team_id THEN 1 ELSE 0 END) AS toss_wins,
    SUM(CASE WHEN td.toss_winner_id = t.team_id AND m.winner_id = t.team_id THEN 1 ELSE 0 END) AS toss_and_match_wins,
    ROUND(
        (SUM(CASE WHEN td.toss_winner_id = t.team_id AND m.winner_id = t.team_id THEN 1 ELSE 0 END)::NUMERIC / 
         NULLIF(SUM(CASE WHEN td.toss_winner_id = t.team_id THEN 1 ELSE 0 END), 0)) * 100, 2
    ) AS toss_conversion_pct
FROM ipl.teams t
JOIN ipl.matches m ON m.team_1_id = t.team_id OR m.team_2_id = t.team_id
LEFT JOIN ipl.toss_details td ON m.match_id = td.match_id
GROUP BY t.team_id, t.team_name
ORDER BY toss_conversion_pct DESC;


-- Query 3: Head-to-Head Records between Franchises
-- Business Use Case: Generate media metrics and rivalry profiles for match previews.
-- Optimization: Index on matches(team_1_id, team_2_id, winner_id).
WITH matchups AS (
    SELECT 
        CASE WHEN team_1_id < team_2_id THEN team_1_id ELSE team_2_id END AS t1,
        CASE WHEN team_1_id < team_2_id THEN team_2_id ELSE team_1_id END AS t2,
        winner_id,
        match_id
    FROM ipl.matches
    WHERE winner_id IS NOT NULL
)
SELECT 
    t1_meta.team_name AS team_a,
    t2_meta.team_name AS team_b,
    COUNT(m.match_id) AS total_played,
    SUM(CASE WHEN m.winner_id = m.t1 THEN 1 ELSE 0 END) AS team_a_wins,
    SUM(CASE WHEN m.winner_id = m.t2 THEN 1 ELSE 0 END) AS team_b_wins
FROM matchups m
JOIN ipl.teams t1_meta ON m.t1 = t1_meta.team_id
JOIN ipl.teams t2_meta ON m.t2 = t2_meta.team_id
GROUP BY t1_meta.team_name, t2_meta.team_name
ORDER BY total_played DESC;


-- Query 4: YoY Performance Progression (Using Window Functions)
-- Business Use Case: Track seasonal trend of franchises (rebuilding vs declining cycles).
WITH season_stats AS (
    SELECT 
        ts.team_id,
        t.team_name,
        ts.season_id,
        ts.points,
        LAG(ts.points) OVER (PARTITION BY ts.team_id ORDER BY ts.season_id) AS prev_points
    FROM ipl.team_statistics ts
    JOIN ipl.teams t ON ts.team_id = t.team_id
)
SELECT 
    team_name,
    season_id,
    points AS current_season_points,
    COALESCE(prev_points, 0) AS previous_season_points,
    (points - COALESCE(prev_points, 0)) AS points_difference
FROM season_stats
ORDER BY team_name, season_id;


-- Query 5: Overall Historical Success Rankings
-- Business Use Case: Establish franchise value rankings.
WITH finals AS (
    SELECT winner_team_id, COUNT(*) AS titles
    FROM ipl.seasons
    WHERE winner_team_id IS NOT NULL
    GROUP BY winner_team_id
),
overall_games AS (
    SELECT 
        t.team_id,
        t.team_name,
        COUNT(m.match_id) AS played,
        SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END) AS wins
    FROM ipl.teams t
    JOIN ipl.matches m ON m.team_1_id = t.team_id OR m.team_2_id = t.team_id
    GROUP BY t.team_id, t.team_name
)
SELECT 
    og.team_name,
    og.played AS matches_played,
    og.wins AS matches_won,
    ROUND((og.wins::NUMERIC / og.played) * 100, 2) AS overall_win_pct,
    COALESCE(f.titles, 0) AS titles_won,
    RANK() OVER (ORDER BY COALESCE(f.titles, 0) DESC, og.wins DESC) AS success_rank
FROM overall_games og
LEFT JOIN finals f ON og.team_id = f.winner_team_id
ORDER BY success_rank;


-- Query 6: Team Dependency Index (Top 3 Batsmen Contributions)
-- Business Use Case: Identify if a team depends too heavily on its top 3 batsmen ("top-heavy").
WITH player_match_runs AS (
    SELECT 
        bs.match_id,
        pms.team_id,
        bs.player_id,
        bs.runs_scored,
        -- Rank batsmen runs per match per team
        ROW_NUMBER() OVER (PARTITION BY bs.match_id, pms.team_id ORDER BY bs.runs_scored DESC) as batsman_rank
    FROM ipl.batting_statistics bs
    JOIN ipl.player_match_statistics pms ON bs.player_id = pms.player_id AND bs.match_id = pms.match_id
),
top3_contrib AS (
    SELECT 
        match_id,
        team_id,
        SUM(CASE WHEN batsman_rank <= 3 THEN runs_scored ELSE 0 END) AS top_3_runs,
        SUM(runs_scored) AS team_total_batting_runs
    FROM player_match_runs
    GROUP BY match_id, team_id
)
SELECT 
    t.team_name,
    COUNT(tc.match_id) AS matches_count,
    ROUND(AVG(tc.top_3_runs), 2) AS avg_top_3_runs,
    ROUND(AVG(tc.team_total_batting_runs), 2) AS avg_team_runs,
    ROUND(AVG(tc.top_3_runs::DECIMAL / NULLIF(tc.team_total_batting_runs, 0)) * 100, 2) AS top_3_dependency_pct
FROM top3_contrib tc
JOIN ipl.teams t ON tc.team_id = t.team_id
GROUP BY t.team_name
ORDER BY top_3_dependency_pct DESC;


-- Query 7: Team Running Average Runs (3-Match Rolling Window)
-- Business Use Case: Measure current form trends for sports betting or team selectors.
WITH match_runs AS (
    SELECT 
        m.match_id,
        m.match_date,
        pms.team_id,
        SUM(bs.runs_scored) AS runs
    FROM ipl.matches m
    JOIN ipl.player_match_statistics pms ON m.match_id = pms.match_id
    JOIN ipl.batting_statistics bs ON pms.player_id = bs.player_id AND m.match_id = bs.match_id
    GROUP BY m.match_id, m.match_date, pms.team_id
)
SELECT 
    t.team_name,
    mr.match_date,
    mr.runs AS match_score,
    ROUND(
        AVG(mr.runs) OVER (
            PARTITION BY mr.team_id 
            ORDER BY mr.match_date 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_3_match_avg_score
FROM match_runs mr
JOIN ipl.teams t ON mr.team_id = t.team_id
ORDER BY t.team_name, mr.match_date;


-- Query 8: Performance grouped by Season and City (Using ROLLUP)
-- Business Use Case: View scheduling results and venue records at different detail levels.
SELECT 
    m.season_id,
    v.venue_name,
    COUNT(m.match_id) AS total_matches_played,
    COUNT(m.winner_id) AS matches_won
FROM ipl.matches m
JOIN ipl.venues v ON m.venue_id = v.venue_id
GROUP BY ROLLUP (m.season_id, v.venue_name)
ORDER BY m.season_id NULLS LAST, v.venue_name NULLS LAST;


-- Query 9: Teams Net Run Rate calculation (Batting vs Bowling Aggregates)
-- Business Use Case: Re-calculate Net Run Rate based on raw delivery metrics.
-- Optimization: Index on ball_by_ball_deliveries(match_id).
WITH batting_runs AS (
    SELECT 
        m.season_id,
        pms.team_id,
        SUM(bd.runs_total) AS runs_scored,
        COUNT(bd.delivery_id) AS balls_faced
    FROM ipl.ball_by_ball_deliveries bd
    JOIN ipl.matches m ON bd.match_id = m.match_id
    JOIN ipl.player_match_statistics pms ON bd.batsman_id = pms.player_id AND bd.match_id = pms.match_id
    GROUP BY m.season_id, pms.team_id
),
bowling_runs AS (
    SELECT 
        m.season_id,
        pms.team_id,
        SUM(bd.runs_total) AS runs_conceded,
        COUNT(bd.delivery_id) AS balls_bowled
    FROM ipl.ball_by_ball_deliveries bd
    JOIN ipl.matches m ON bd.match_id = m.match_id
    JOIN ipl.player_match_statistics pms ON bd.bowler_id = pms.player_id AND bd.match_id = pms.match_id
    GROUP BY m.season_id, pms.team_id
)
SELECT 
    t.team_name,
    br.season_id,
    ROUND((br.runs_scored::DECIMAL / (br.balls_faced / 6.0)) - (bor.runs_conceded::DECIMAL / (bor.balls_bowled / 6.0)), 3) AS calculated_nrr
FROM batting_runs br
JOIN bowling_runs bor ON br.team_id = bor.team_id AND br.season_id = bor.season_id
JOIN ipl.teams t ON br.team_id = t.team_id
ORDER BY br.season_id, calculated_nrr DESC;


-- Query 10: Performance Under Chase Pressures (Required RR > 10)
-- Business Use Case: Assess team capability in chasing steep fourth-innings targets.
WITH match_targets AS (
    -- Innings 1 runs + 1
    SELECT 
        match_id,
        SUM(runs_total) + 1 AS target
    FROM ipl.ball_by_ball_deliveries
    WHERE innings = 1
    GROUP BY match_id
),
chase_results AS (
    SELECT 
        m.match_id,
        m.team_2_id AS chasing_team_id,
        mt.target,
        SUM(bd.runs_total) AS runs_chased,
        CASE WHEN m.winner_id = m.team_2_id THEN 1 ELSE 0 END AS won
    FROM ipl.matches m
    JOIN match_targets mt ON m.match_id = mt.match_id
    JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id AND bd.innings = 2
    GROUP BY m.match_id, m.team_2_id, mt.target, m.winner_id
)
SELECT 
    t.team_name,
    COUNT(cr.match_id) AS total_steep_chases,
    SUM(cr.won) AS successful_steep_chases,
    ROUND((SUM(cr.won)::DECIMAL / COUNT(cr.match_id)) * 100, 2) AS success_pct
FROM chase_results cr
JOIN ipl.teams t ON cr.chasing_team_id = t.team_id
-- Filter only steep targets (arbitrary high run requirements target >= 180)
WHERE cr.target >= 180
GROUP BY t.team_name
ORDER BY success_pct DESC;
