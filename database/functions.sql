-- ============================================================================
-- IPL Analytics Platform Database Functions
-- Reusable mathematical and domain calculators for sports metrics.
-- ============================================================================

CREATE OR REPLACE FUNCTION ipl.fn_calculate_strike_rate(runs INT, balls INT)
RETURNS DECIMAL(6, 2) AS $$
BEGIN
    IF balls IS NULL OR balls = 0 THEN
        RETURN 0.00;
    END IF;
    RETURN ROUND((runs::DECIMAL / balls::DECIMAL) * 100.0, 2);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION ipl.fn_calculate_economy_rate(runs INT, balls_bowled INT)
RETURNS DECIMAL(4, 2) AS $$
DECLARE
    overs DECIMAL(5, 2);
BEGIN
    IF balls_bowled IS NULL OR balls_bowled = 0 THEN
        RETURN 0.00;
    END IF;
    overs := balls_bowled::DECIMAL / 6.0;
    RETURN ROUND(runs::DECIMAL / overs, 2);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION ipl.fn_calculate_batting_average(runs INT, dismissals INT)
RETURNS DECIMAL(5, 2) AS $$
BEGIN
    IF dismissals IS NULL OR dismissals = 0 THEN
        -- If never dismissed, return total runs scored as standard or NULL.
        -- Standard cricket stats usually treat it as undefined, but here we return total runs.
        RETURN runs::DECIMAL;
    END IF;
    RETURN ROUND(runs::DECIMAL / dismissals::DECIMAL, 2);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION ipl.fn_calculate_bowling_average(runs INT, wickets INT)
RETURNS DECIMAL(5, 2) AS $$
BEGIN
    IF wickets IS NULL OR wickets = 0 THEN
        RETURN 0.00;
    END IF;
    RETURN ROUND(runs::DECIMAL / wickets::DECIMAL, 2);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION ipl.fn_convert_overs_to_balls(overs_fraction DECIMAL(3, 1))
RETURNS INT AS $$
DECLARE
    whole_overs INT;
    balls INT;
BEGIN
    IF overs_fraction IS NULL THEN
        RETURN 0;
    END IF;
    whole_overs := TRUNC(overs_fraction);
    balls := (overs_fraction - whole_overs) * 10;
    RETURN (whole_overs * 6) + balls;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION ipl.fn_calculate_match_fantasy_points(
    runs_scored INT,
    fours INT,
    sixes INT,
    wickets_taken INT,
    catches_taken INT,
    stumpings_made INT,
    maiden_overs INT
)
RETURNS INT AS $$
DECLARE
    points INT := 0;
BEGIN
    -- Standard Dream11 / Fantasy scoring guidelines (Simplified standard)
    points := points + (COALESCE(runs_scored, 0) * 1);              -- 1 point per run
    points := points + (COALESCE(fours, 0) * 1);                    -- +1 point per boundary
    points := points + (COALESCE(sixes, 0) * 2);                    -- +2 points per six
    points := points + (COALESCE(wickets_taken, 0) * 25);           -- 25 points per wicket (excluding run outs)
    points := points + (COALESCE(catches_taken, 0) * 8);            -- 8 points per catch
    points := points + (COALESCE(stumpings_made, 0) * 12);          -- 12 points per stumping
    points := points + (COALESCE(maiden_overs, 0) * 8);             -- 8 points per maiden over
    
    -- Milestones
    IF runs_scored >= 100 THEN
        points := points + 16;                                      -- Century bonus
    ELSIF runs_scored >= 50 THEN
        points := points + 8;                                       -- Half-century bonus
    END IF;

    IF wickets_taken >= 5 THEN
        points := points + 16;                                      -- 5-wicket haul
    ELSIF wickets_taken >= 3 THEN
        points := points + 8;                                       -- 3-wicket haul
    END IF;

    RETURN points;
END;
$$ LANGUAGE plpgsql;
