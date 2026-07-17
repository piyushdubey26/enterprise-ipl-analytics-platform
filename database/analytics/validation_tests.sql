-- ============================================================================
-- IPL Analytics Platform: SQL Validation Tests
-- File: database/analytics/validation_tests.sql
-- ============================================================================

-- Assertion 1: Total runs in batting statistics must match sum of batsman runs in deliveries.
-- Business Context: Ensure player stats calculations are aligned with raw logs.
SELECT 
    CASE 
        WHEN (SELECT SUM(runs_scored) FROM ipl.batting_statistics) = 
             (SELECT SUM(runs_batsman) FROM ipl.ball_by_ball_deliveries) 
        THEN 'PASS'
        ELSE 'FAIL'
    END AS assertion_runs_scored_match;


-- Assertion 2: Total wickets taken in bowling statistics must match deliveries wicket count.
-- Business Context: Verifies that custom bowler aggregates align with ball logs.
SELECT 
    CASE 
        WHEN (SELECT SUM(wickets_taken) FROM ipl.bowling_statistics) = 
             (SELECT COUNT(*) FROM ipl.ball_by_ball_deliveries WHERE is_wicket = TRUE AND dismissal_kind NOT IN ('run out', 'retired hurt', 'obstructing the field')) 
        THEN 'PASS'
        ELSE 'FAIL'
    END AS assertion_wickets_match;


-- Assertion 3: Match wins count matches winner records.
-- Business Context: Verifies matches winner counts align with seasonal standing records.
SELECT 
    CASE 
        WHEN (SELECT COUNT(*) FROM ipl.matches WHERE winner_id IS NOT NULL) = 
             (SELECT SUM(matches_won) FROM ipl.team_statistics) 
        THEN 'PASS'
        ELSE 'FAIL'
    END AS assertion_seasonal_wins_match;


-- Assertion 4: Total match count must match seasonal total matches played.
-- Note: Each match involves two teams, so sum of team matches played is double the total matches count.
SELECT 
    CASE 
        WHEN (SELECT SUM(matches_played) FROM ipl.team_statistics) = 
             (SELECT COUNT(*) * 2 FROM ipl.matches WHERE result_type IN ('runs', 'wickets', 'tie')) 
        THEN 'PASS'
        ELSE 'FAIL'
    END AS assertion_matches_played_match;


-- Assertion 5: Deliveries runs totals integrity constraint.
-- Business Context: Ensure extra runs plus batsman runs always equals total runs.
SELECT 
    CASE 
        WHEN (SELECT COUNT(*) FROM ipl.ball_by_ball_deliveries WHERE runs_total <> runs_batsman + runs_extras) = 0 
        THEN 'PASS'
        ELSE 'FAIL'
    END AS assertion_runs_math_integrity;
