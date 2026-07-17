-- ============================================================================
-- IPL Analytics Platform Stored Procedures
-- High-performance batch modifications and administrative triggers.
-- ============================================================================

-- 1. Insert Match
CREATE OR REPLACE PROCEDURE ipl.sp_insert_match(
    p_match_id INT,
    p_season_id VARCHAR,
    p_match_date DATE,
    p_venue_id INT,
    p_team_1_id INT,
    p_team_2_id INT,
    p_result_type VARCHAR,
    p_win_margin INT,
    p_winner_id INT,
    p_pom_id INT
)
AS $$
BEGIN
    INSERT INTO ipl.matches (
        match_id, season_id, match_date, venue_id, team_1_id, team_2_id,
        result_type, win_margin, winner_id, player_of_match_id
    ) VALUES (
        p_match_id, p_season_id, p_match_date, p_venue_id, p_team_1_id, p_team_2_id,
        p_result_type, p_win_margin, p_winner_id, p_pom_id
    )
    ON CONFLICT (match_id) DO UPDATE SET
        season_id = EXCLUDED.season_id,
        match_date = EXCLUDED.match_date,
        venue_id = EXCLUDED.venue_id,
        team_1_id = EXCLUDED.team_1_id,
        team_2_id = EXCLUDED.team_2_id,
        result_type = EXCLUDED.result_type,
        win_margin = EXCLUDED.win_margin,
        winner_id = EXCLUDED.winner_id,
        player_of_match_id = EXCLUDED.player_of_match_id;
END;
$$ LANGUAGE plpgsql;


-- 2. Update Player Career Statistics
CREATE OR REPLACE PROCEDURE ipl.sp_update_player_career(p_player_id INT)
AS $$
DECLARE
    v_matches_played INT := 0;
    v_total_runs INT := 0;
    v_balls_faced INT := 0;
    v_dismissals INT := 0;
    v_bat_avg DECIMAL(5, 2) := 0.00;
    v_bat_sr DECIMAL(6, 2) := 0.00;
    
    v_wickets INT := 0;
    v_runs_conceded INT := 0;
    v_balls_bowled INT := 0;
    v_bowl_avg DECIMAL(5, 2) := 0.00;
    v_bowl_econ DECIMAL(4, 2) := 0.00;
    
    v_catches INT := 0;
    v_stumpings INT := 0;
BEGIN
    -- Batting Aggregations
    SELECT 
        COUNT(DISTINCT match_id),
        SUM(runs_scored),
        SUM(balls_faced)
    INTO v_matches_played, v_total_runs, v_balls_faced
    FROM ipl.batting_statistics
    WHERE player_id = p_player_id;

    -- Count dismissals (from ball-by-ball deliveries where dismissed_player_id = p_player_id)
    SELECT COUNT(*)
    INTO v_dismissals
    FROM ipl.ball_by_ball_deliveries
    WHERE dismissed_player_id = p_player_id;

    -- Bowling Aggregations
    SELECT
        SUM(wickets_taken),
        SUM(runs_conceded),
        SUM(ipl.fn_convert_overs_to_balls(overs_bowled))
    INTO v_wickets, v_runs_conceded, v_balls_bowled
    FROM ipl.bowling_statistics
    WHERE player_id = p_player_id;

    -- Fielding Aggregations
    SELECT
        SUM(catches),
        SUM(stumpings)
    INTO v_catches, v_stumpings
    FROM ipl.fielding_statistics
    WHERE player_id = p_player_id;

    -- Calculations using formulas
    v_bat_avg := ipl.fn_calculate_batting_average(v_total_runs, v_dismissals);
    v_bat_sr := ipl.fn_calculate_strike_rate(v_total_runs, v_balls_faced);
    v_bowl_avg := ipl.fn_calculate_bowling_average(v_runs_conceded, v_wickets);
    v_bowl_econ := ipl.fn_calculate_economy_rate(v_runs_conceded, v_balls_bowled);

    -- Upsert career row
    INSERT INTO ipl.player_career_statistics (
        player_id, matches_played, total_runs, total_balls_faced,
        batting_average, batting_strike_rate, total_wickets,
        total_runs_conceded, total_balls_bowled, bowling_average,
        bowling_economy, catches_taken, stumpings_made
    ) VALUES (
        p_player_id, COALESCE(v_matches_played, 0), COALESCE(v_total_runs, 0), COALESCE(v_balls_faced, 0),
        v_bat_avg, v_bat_sr, COALESCE(v_wickets, 0),
        COALESCE(v_runs_conceded, 0), COALESCE(v_balls_bowled, 0), v_bowl_avg,
        v_bowl_econ, COALESCE(v_catches, 0), COALESCE(v_stumpings, 0)
    )
    ON CONFLICT (player_id) DO UPDATE SET
        matches_played = EXCLUDED.matches_played,
        total_runs = EXCLUDED.total_runs,
        total_balls_faced = EXCLUDED.total_balls_faced,
        batting_average = EXCLUDED.batting_average,
        batting_strike_rate = EXCLUDED.batting_strike_rate,
        total_wickets = EXCLUDED.total_wickets,
        total_runs_conceded = EXCLUDED.total_runs_conceded,
        total_balls_bowled = EXCLUDED.total_balls_bowled,
        bowling_average = EXCLUDED.bowling_average,
        bowling_economy = EXCLUDED.bowling_economy,
        catches_taken = EXCLUDED.catches_taken,
        stumpings_made = EXCLUDED.stumpings_made;
END;
$$ LANGUAGE plpgsql;


-- 3. Calculate Fantasy Score
CREATE OR REPLACE PROCEDURE ipl.sp_calculate_fantasy_score(p_match_id INT)
AS $$
BEGIN
    -- Delete previous calculations for clean recalculation
    DELETE FROM ipl.fantasy_scores WHERE match_id = p_match_id;

    -- Compute and insert fantasy points for all active players in this match
    INSERT INTO ipl.fantasy_scores (match_id, player_id, points)
    SELECT 
        pms.match_id,
        pms.player_id,
        ipl.fn_calculate_match_fantasy_points(
            COALESCE(bat.runs_scored, 0),
            COALESCE(bat.fours, 0),
            COALESCE(bat.sixes, 0),
            COALESCE(bowl.wickets_taken, 0),
            COALESCE(fld.catches, 0),
            COALESCE(fld.stumpings, 0),
            COALESCE(bowl.maiden_overs, 0)
        ) AS points
    FROM ipl.player_match_statistics pms
    LEFT JOIN ipl.batting_statistics bat ON pms.player_id = bat.player_id AND pms.match_id = bat.match_id
    LEFT JOIN ipl.bowling_statistics bowl ON pms.player_id = bowl.player_id AND pms.match_id = bowl.match_id
    LEFT JOIN ipl.fielding_statistics fld ON pms.player_id = fld.player_id AND pms.match_id = fld.match_id
    WHERE pms.match_id = p_match_id;
END;
$$ LANGUAGE plpgsql;


-- 4. Generate Season Summary
CREATE OR REPLACE PROCEDURE ipl.sp_generate_season_summary(p_season_id VARCHAR)
AS $$
BEGIN
    -- Populates/re-computes ipl.team_statistics for a given season
    -- Delete existing season records
    DELETE FROM ipl.team_statistics WHERE season_id = p_season_id;

    -- Insert updated records based on match statistics
    INSERT INTO ipl.team_statistics (team_id, season_id, matches_played, matches_won, matches_lost, points)
    SELECT 
        t.team_id,
        p_season_id,
        COUNT(m.match_id) AS matches_played,
        SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END) AS matches_won,
        SUM(CASE WHEN m.winner_id <> t.team_id AND m.winner_id IS NOT NULL THEN 1 ELSE 0 END) AS matches_lost,
        SUM(CASE WHEN m.winner_id = t.team_id THEN 2 ELSE 0 END) AS points -- 2 points per win
    FROM ipl.teams t
    JOIN ipl.matches m ON (m.team_1_id = t.team_id OR m.team_2_id = t.team_id)
    WHERE m.season_id = p_season_id
    GROUP BY t.team_id;
END;
$$ LANGUAGE plpgsql;


-- 5. Refresh Statistics
CREATE OR REPLACE PROCEDURE ipl.sp_refresh_statistics(p_season_id VARCHAR DEFAULT NULL)
AS $$
DECLARE
    r_player RECORD;
    r_match RECORD;
    v_season VARCHAR(10);
BEGIN
    -- If season is provided, only process that season, else process all
    FOR v_season IN 
        SELECT DISTINCT season_id FROM ipl.seasons WHERE (p_season_id IS NULL OR season_id = p_season_id)
    LOOP
        -- 1. Refresh Team Statistics for season
        CALL ipl.sp_generate_season_summary(v_season);
        
        -- 2. Recalculate Fantasy Score for all matches in season
        FOR r_match IN 
            SELECT match_id FROM ipl.matches WHERE season_id = v_season
        LOOP
            CALL ipl.sp_calculate_fantasy_score(r_match.match_id);
        END LOOP;
    END LOOP;

    -- 3. Recalculate career stats for all players
    FOR r_player IN SELECT player_id FROM ipl.players LOOP
        CALL ipl.sp_update_player_career(r_player.player_id);
    END LOOP;
END;
$$ LANGUAGE plpgsql;
