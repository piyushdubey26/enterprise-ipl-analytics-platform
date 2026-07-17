-- ============================================================================
-- IPL Analytics Platform: Powerplay Analytics
-- File: database/analytics/10_powerplay_analytics.sql
-- ============================================================================

-- Query 1: Powerplay Run Rate YoY (Overs 0-5 runs)
-- Business Use Case: Measure changes in opening batsman aggression over years.
-- Optimization: Index on ball_by_ball_deliveries(over_num).
SELECT 
    m.season_id,
    SUM(bd.runs_total) AS powerplay_runs,
    COUNT(bd.delivery_id) AS powerplay_balls,
    ROUND((SUM(bd.runs_total)::DECIMAL / COUNT(bd.delivery_id)) * 6.0, 2) AS powerplay_run_rate
FROM ipl.matches m
JOIN ipl.ball_by_ball_deliveries bd ON m.match_id = bd.match_id
WHERE bd.over_num BETWEEN 0 AND 5
GROUP BY m.season_id
ORDER BY m.season_id DESC;


-- Query 2: Best Powerplay Batsmen (Minimum 120 balls faced)
-- Business Use Case: Find explosive openers who maximize fields restrictions.
SELECT 
    bd.batsman_id,
    p.player_name,
    SUM(bd.runs_batsman) AS runs,
    COUNT(bd.delivery_id) AS balls_faced,
    ROUND((SUM(bd.runs_batsman)::DECIMAL / NULLIF(COUNT(bd.delivery_id), 0)) * 100, 2) AS strike_rate,
    SUM(CASE WHEN bd.runs_batsman = 4 THEN 1 ELSE 0 END) AS fours,
    SUM(CASE WHEN bd.runs_batsman = 6 THEN 1 ELSE 0 END) AS sixes
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.batsman_id = p.player_id
WHERE bd.over_num BETWEEN 0 AND 5
GROUP BY bd.batsman_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 120
ORDER BY strike_rate DESC
LIMIT 10;


-- Query 3: Best Powerplay Bowlers (Minimum 120 balls bowled)
-- Business Use Case: Find bowlers capable of choking runs under field restrictions.
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(bd.delivery_id) / 6 AS overs_bowled,
    SUM(bd.runs_total) AS runs_conceded,
    ROUND(SUM(bd.runs_total) / (COUNT(bd.delivery_id) / 6.0), 2) AS economy_rate
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 0 AND 5
GROUP BY bd.bowler_id, p.player_name
HAVING COUNT(bd.delivery_id) >= 120
ORDER BY economy_rate ASC
LIMIT 10;


-- Query 4: Most Powerplay Wickets (Bowlers)
-- Business Use Case: Identify opening strike bowlers.
SELECT 
    bd.bowler_id,
    p.player_name,
    COUNT(CASE WHEN bd.is_wicket = TRUE AND bd.dismissal_kind NOT IN ('run out', 'retired hurt') THEN 1 END) AS powerplay_wickets
FROM ipl.ball_by_ball_deliveries bd
JOIN ipl.players p ON bd.bowler_id = p.player_id
WHERE bd.over_num BETWEEN 0 AND 5
GROUP BY bd.bowler_id, p.player_name
ORDER BY powerplay_wickets DESC
LIMIT 10;


-- Query 5: Team Powerplay Dominance (Runs Scored vs Runs Conceded)
-- Business Use Case: Measure which franchises dominate the opening phases of games.
WITH team_pp_scored AS (
    SELECT 
        m.season_id,
        pms.team_id,
        AVG(pp.runs) AS avg_scored,
        AVG(pp.wickets) AS avg_wickets_lost
    FROM ipl.powerplay_summary pp
    JOIN ipl.matches m ON pp.match_id = m.match_id
    -- join to match stats to resolve team batting in this innings
    -- innings 1 batting team = team_1, innings 2 batting team = team_2
    JOIN ipl.player_match_statistics pms ON pp.match_id = pms.match_id
    GROUP BY m.season_id, pms.team_id
)
SELECT 
    t.team_name,
    pps.season_id,
    ROUND(pps.avg_scored, 2) AS average_powerplay_runs_scored,
    ROUND(pps.avg_wickets_lost, 2) AS average_wickets_lost
FROM team_pp_scored pps
JOIN ipl.teams t ON pps.team_id = t.team_id
ORDER BY pps.season_id DESC, average_powerplay_runs_scored DESC;


-- Query 6: Powerplay Score vs Win Rate Correlation
-- Business Use Case: Validate if high-scoring powerplays (>= 50 runs) lead to match wins.
WITH pp_score_wins AS (
    SELECT 
        pp.match_id,
        m.winner_id,
        -- batting team logic
        CASE WHEN pp.innings = 1 THEN m.team_1_id ELSE m.team_2_id END AS batting_team_id,
        pp.runs
    FROM ipl.powerplay_summary pp
    JOIN ipl.matches m ON pp.match_id = m.match_id
)
SELECT 
    CASE WHEN runs >= 50 THEN 'High Scoring PP (>=50)' ELSE 'Low/Normal PP (<50)' END AS pp_category,
    COUNT(match_id) AS total_cases,
    SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END) AS wins,
    ROUND(
        (SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(match_id)) * 100, 2
    ) AS win_rate_pct
FROM pp_score_wins
GROUP BY 1;


-- Query 7: Powerplay Wickets Lost vs Win Rate Correlation
-- Business Use Case: Determine if early wickets derail matches outcomes.
WITH pp_wicket_wins AS (
    SELECT 
        pp.match_id,
        m.winner_id,
        CASE WHEN pp.innings = 1 THEN m.team_1_id ELSE m.team_2_id END AS batting_team_id,
        pp.wickets
    FROM ipl.powerplay_summary pp
    JOIN ipl.matches m ON pp.match_id = m.match_id
)
SELECT 
    wickets AS powerplay_wickets_lost,
    COUNT(match_id) AS total_cases,
    SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END) AS wins,
    ROUND(
        (SUM(CASE WHEN winner_id = batting_team_id THEN 1 ELSE 0 END)::NUMERIC / 
         COUNT(match_id)) * 100, 2
    ) AS win_rate_pct
FROM pp_wicket_wins
GROUP BY wickets
ORDER BY wickets;


-- Query 8: Best Powerplay Bowlers YoY (Economy change)
-- Business Use Case: Detect if a bowler's early overs efficiency is declining.
WITH bowler_pp_yearly AS (
    SELECT 
        bd.bowler_id,
        p.player_name,
        m.season_id,
        SUM(bd.runs_total) AS runs,
        COUNT(bd.delivery_id) AS balls,
        ROUND(SUM(bd.runs_total) / (COUNT(bd.delivery_id) / 6.0), 2) AS econ
    FROM ipl.ball_by_ball_deliveries bd
    JOIN ipl.players p ON bd.bowler_id = p.player_id
    JOIN ipl.matches m ON bd.match_id = m.match_id
    WHERE bd.over_num BETWEEN 0 AND 5
    GROUP BY bd.bowler_id, p.player_name, m.season_id
    HAVING COUNT(bd.delivery_id) >= 60
)
SELECT 
    player_name,
    season_id,
    econ AS pp_economy,
    ROUND(econ - LAG(econ) OVER (PARTITION BY bowler_id ORDER BY season_id), 2) AS yoy_economy_delta
FROM bowler_pp_yearly
ORDER BY player_name, season_id;


-- Query 9: Powerplay scoring delta: Innings 1 vs Innings 2 by Venue
-- Business Use Case: Verify if pitches slow down early in matches.
SELECT 
    v.venue_name,
    ROUND(AVG(CASE WHEN pp.innings = 1 THEN pp.runs END), 2) AS avg_pp_runs_innings_1,
    ROUND(AVG(CASE WHEN pp.innings = 2 THEN pp.runs END), 2) AS avg_pp_runs_innings_2,
    ROUND(
        AVG(CASE WHEN pp.innings = 1 THEN pp.runs END) - 
        AVG(CASE WHEN pp.innings = 2 THEN pp.runs END), 2
    ) AS pp_chase_difficulty_delta
FROM ipl.powerplay_summary pp
JOIN ipl.matches m ON pp.match_id = m.match_id
JOIN ipl.venues v ON m.venue_id = v.venue_id
GROUP BY v.venue_name
ORDER BY pp_chase_difficulty_delta DESC;


-- Query 10: Seasonal powerplay stats using ROLLUP
-- Business Use Case: Yearly high level reports formatting.
SELECT 
    m.season_id,
    pp.innings,
    ROUND(AVG(pp.runs), 2) AS avg_pp_runs
FROM ipl.powerplay_summary pp
JOIN ipl.matches m ON pp.match_id = m.match_id
GROUP BY ROLLUP(m.season_id, pp.innings)
ORDER BY m.season_id NULLS LAST, pp.innings NULLS LAST;
