-- ============================================================================
-- IPL Analytics Platform Database Indexes
-- Performance indexes on foreign keys and frequently queried filter columns.
-- ============================================================================

-- Cities
CREATE INDEX IF NOT EXISTS idx_cities_country_id ON ipl.cities(country_id);

-- Venues
CREATE INDEX IF NOT EXISTS idx_venues_city_id ON ipl.venues(city_id);

-- Teams
CREATE INDEX IF NOT EXISTS idx_teams_home_venue ON ipl.teams(home_venue_id);

-- Players
CREATE INDEX IF NOT EXISTS idx_players_country_id ON ipl.players(country_id);
CREATE INDEX IF NOT EXISTS idx_players_name ON ipl.players(player_name);

-- Captains
CREATE INDEX IF NOT EXISTS idx_captains_player_id ON ipl.captains(player_id);
CREATE INDEX IF NOT EXISTS idx_captains_team_id ON ipl.captains(team_id);
CREATE INDEX IF NOT EXISTS idx_captains_season_id ON ipl.captains(season_id);

-- Umpires
CREATE INDEX IF NOT EXISTS idx_umpires_country_id ON ipl.umpires(country_id);

-- Matches
CREATE INDEX IF NOT EXISTS idx_matches_season_id ON ipl.matches(season_id);
CREATE INDEX IF NOT EXISTS idx_matches_venue_id ON ipl.matches(venue_id);
CREATE INDEX IF NOT EXISTS idx_matches_team_1_id ON ipl.matches(team_1_id);
CREATE INDEX IF NOT EXISTS idx_matches_team_2_id ON ipl.matches(team_2_id);
CREATE INDEX IF NOT EXISTS idx_matches_winner_id ON ipl.matches(winner_id);
CREATE INDEX IF NOT EXISTS idx_matches_date ON ipl.matches(match_date);

-- Match Officials
CREATE INDEX IF NOT EXISTS idx_officials_match_id ON ipl.match_officials(match_id);

-- Ball By Ball Deliveries
-- Multi-column composite index for over/ball updates and matches lookups
CREATE INDEX IF NOT EXISTS idx_deliveries_match_innings_over ON ipl.ball_by_ball_deliveries(match_id, innings, over_num);
CREATE INDEX IF NOT EXISTS idx_deliveries_batsman_id ON ipl.ball_by_ball_deliveries(batsman_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_bowler_id ON ipl.ball_by_ball_deliveries(bowler_id);
CREATE INDEX IF NOT EXISTS idx_deliveries_wicket ON ipl.ball_by_ball_deliveries(is_wicket) WHERE is_wicket = TRUE;

-- Batting Statistics
CREATE INDEX IF NOT EXISTS idx_batting_player_id ON ipl.batting_statistics(player_id);
CREATE INDEX IF NOT EXISTS idx_batting_match_id ON ipl.batting_statistics(match_id);

-- Bowling Statistics
CREATE INDEX IF NOT EXISTS idx_bowling_player_id ON ipl.bowling_statistics(player_id);
CREATE INDEX IF NOT EXISTS idx_bowling_match_id ON ipl.bowling_statistics(match_id);

-- Fielding Statistics
CREATE INDEX IF NOT EXISTS idx_fielding_player_id ON ipl.fielding_statistics(player_id);
CREATE INDEX IF NOT EXISTS idx_fielding_match_id ON ipl.fielding_statistics(match_id);

-- Player Match Statistics
CREATE INDEX IF NOT EXISTS idx_pmstats_match_id ON ipl.player_match_statistics(match_id);
CREATE INDEX IF NOT EXISTS idx_pmstats_player_id ON ipl.player_match_statistics(player_id);

-- Partnerships
CREATE INDEX IF NOT EXISTS idx_partnerships_match ON ipl.partnerships(match_id);
CREATE INDEX IF NOT EXISTS idx_partnerships_players ON ipl.partnerships(batsman_1_id, batsman_2_id);

-- Player Auction History
CREATE INDEX IF NOT EXISTS idx_auction_player ON ipl.player_auction_history(player_id);
CREATE INDEX IF NOT EXISTS idx_auction_season ON ipl.player_auction_history(season_id);
CREATE INDEX IF NOT EXISTS idx_auction_team ON ipl.player_auction_history(team_id);

-- Injuries
CREATE INDEX IF NOT EXISTS idx_injuries_player ON ipl.injuries(player_id);
CREATE INDEX IF NOT EXISTS idx_injuries_season ON ipl.injuries(season_id);

-- Audit Logs
CREATE INDEX IF NOT EXISTS idx_audit_table_op ON ipl.audit_logs(table_name, operation);
CREATE INDEX IF NOT EXISTS idx_audit_changed_at ON ipl.audit_logs(changed_at);
