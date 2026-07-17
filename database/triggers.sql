-- ============================================================================
-- IPL Analytics Platform Database Triggers
-- Automates statistical aggregations, career tracking, and audits.
-- ============================================================================

-- ============================================================================
-- 1. Auto Update Career Statistics Trigger
-- ============================================================================
CREATE OR REPLACE FUNCTION ipl.trg_fn_auto_update_career()
RETURNS TRIGGER AS $$
DECLARE
    v_player_id INT;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_player_id := OLD.player_id;
    ELSE
        v_player_id := NEW.player_id;
    END IF;
    
    -- Call stored procedure to recalculate career stats
    CALL ipl.sp_update_player_career(v_player_id);
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Apply to Batting Statistics
DROP TRIGGER IF EXISTS trg_batting_career_update ON ipl.batting_statistics;
CREATE TRIGGER trg_batting_career_update
    AFTER INSERT OR UPDATE OR DELETE ON ipl.batting_statistics
    FOR EACH ROW EXECUTE FUNCTION ipl.trg_fn_auto_update_career();

-- Apply to Bowling Statistics
DROP TRIGGER IF EXISTS trg_bowling_career_update ON ipl.bowling_statistics;
CREATE TRIGGER trg_bowling_career_update
    AFTER INSERT OR UPDATE OR DELETE ON ipl.bowling_statistics
    FOR EACH ROW EXECUTE FUNCTION ipl.trg_fn_auto_update_career();

-- Apply to Fielding Statistics
DROP TRIGGER IF EXISTS trg_fielding_career_update ON ipl.fielding_statistics;
CREATE TRIGGER trg_fielding_career_update
    AFTER INSERT OR UPDATE OR DELETE ON ipl.fielding_statistics
    FOR EACH ROW EXECUTE FUNCTION ipl.trg_fn_auto_update_career();


-- ============================================================================
-- 2. Update Team Statistics Trigger
-- ============================================================================
CREATE OR REPLACE FUNCTION ipl.trg_fn_auto_update_team_standings()
RETURNS TRIGGER AS $$
BEGIN
    -- Refresh standings for the team_1 and team_2 on insert/update
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        CALL ipl.sp_generate_season_summary(NEW.season_id);
    END IF;
    
    IF TG_OP = 'DELETE' THEN
        CALL ipl.sp_generate_season_summary(OLD.season_id);
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_matches_standings_update ON ipl.matches;
CREATE TRIGGER trg_matches_standings_update
    AFTER INSERT OR UPDATE OR DELETE ON ipl.matches
    FOR EACH ROW EXECUTE FUNCTION ipl.trg_fn_auto_update_team_standings();


-- ============================================================================
-- 3. Audit Logs Trigger
-- ============================================================================
CREATE OR REPLACE FUNCTION ipl.trg_fn_audit_operation()
RETURNS TRIGGER AS $$
DECLARE
    v_old JSONB := NULL;
    v_new JSONB := NULL;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_old := to_jsonb(OLD);
    ELSIF TG_OP = 'INSERT' THEN
        v_new := to_jsonb(NEW);
    ELSIF TG_OP = 'UPDATE' THEN
        v_old := to_jsonb(OLD);
        v_new := to_jsonb(NEW);
    END IF;

    INSERT INTO ipl.audit_logs (table_name, operation, old_data, new_data)
    VALUES (TG_TABLE_NAME, TG_OP, v_old, v_new);

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Apply Audit to Matches
DROP TRIGGER IF EXISTS trg_audit_matches ON ipl.matches;
CREATE TRIGGER trg_audit_matches
    AFTER INSERT OR UPDATE OR DELETE ON ipl.matches
    FOR EACH ROW EXECUTE FUNCTION ipl.trg_fn_audit_operation();

-- Apply Audit to Players
DROP TRIGGER IF EXISTS trg_audit_players ON ipl.players;
CREATE TRIGGER trg_audit_players
    AFTER INSERT OR UPDATE OR DELETE ON ipl.players
    FOR EACH ROW EXECUTE FUNCTION ipl.trg_fn_audit_operation();
