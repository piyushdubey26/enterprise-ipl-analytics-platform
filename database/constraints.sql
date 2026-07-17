-- ============================================================================
-- IPL Analytics Platform Database Constraints
-- Contains Foreign Key, CHECK, and UNIQUE constraints for data integrity.
-- ============================================================================

-- 1. Cities
ALTER TABLE ipl.cities
    ADD CONSTRAINT fk_cities_countries FOREIGN KEY (country_id) REFERENCES ipl.countries(country_id) ON DELETE CASCADE;

-- 2. Venues
ALTER TABLE ipl.venues
    ADD CONSTRAINT fk_venues_cities FOREIGN KEY (city_id) REFERENCES ipl.cities(city_id) ON DELETE CASCADE,
    ADD CONSTRAINT chk_venues_capacity CHECK (capacity IS NULL OR capacity > 0);

-- 3. Seasons
ALTER TABLE ipl.seasons
    ADD CONSTRAINT fk_seasons_winner FOREIGN KEY (winner_team_id) REFERENCES ipl.teams(team_id) ON DELETE SET NULL,
    ADD CONSTRAINT chk_seasons_dates CHECK (end_date IS NULL OR start_date <= end_date);

-- 4. Teams
ALTER TABLE ipl.teams
    ADD CONSTRAINT fk_teams_venues FOREIGN KEY (home_venue_id) REFERENCES ipl.venues(venue_id) ON DELETE SET NULL;

-- 5. Players
ALTER TABLE ipl.players
    ADD CONSTRAINT fk_players_countries FOREIGN KEY (country_id) REFERENCES ipl.countries(country_id) ON DELETE RESTRICT,
    ADD CONSTRAINT chk_players_hand CHECK (batting_hand IN ('Left-hand bat', 'Right-hand bat') OR batting_hand IS NULL);

-- 6. Captains
ALTER TABLE ipl.captains
    ADD CONSTRAINT fk_captains_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_captains_teams FOREIGN KEY (team_id) REFERENCES ipl.teams(team_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_captains_seasons FOREIGN KEY (season_id) REFERENCES ipl.seasons(season_id) ON DELETE CASCADE,
    ADD CONSTRAINT uq_captains_team_season UNIQUE (team_id, season_id);

-- 7. Umpires
ALTER TABLE ipl.umpires
    ADD CONSTRAINT fk_umpires_countries FOREIGN KEY (country_id) REFERENCES ipl.countries(country_id) ON DELETE RESTRICT;

-- 8. Matches
ALTER TABLE ipl.matches
    ADD CONSTRAINT fk_matches_seasons FOREIGN KEY (season_id) REFERENCES ipl.seasons(season_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_matches_venues FOREIGN KEY (venue_id) REFERENCES ipl.venues(venue_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_matches_team_1 FOREIGN KEY (team_1_id) REFERENCES ipl.teams(team_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_matches_team_2 FOREIGN KEY (team_2_id) REFERENCES ipl.teams(team_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_matches_winner FOREIGN KEY (winner_id) REFERENCES ipl.teams(team_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_matches_pom FOREIGN KEY (player_of_match_id) REFERENCES ipl.players(player_id) ON DELETE SET NULL,
    ADD CONSTRAINT chk_matches_teams CHECK (team_1_id <> team_2_id),
    ADD CONSTRAINT chk_matches_margin CHECK (win_margin IS NULL OR win_margin >= 0);

-- 9. Match Officials
ALTER TABLE ipl.match_officials
    ADD CONSTRAINT fk_officials_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_officials_ump1 FOREIGN KEY (umpire_1_id) REFERENCES ipl.umpires(umpire_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_officials_ump2 FOREIGN KEY (umpire_2_id) REFERENCES ipl.umpires(umpire_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_officials_ump3 FOREIGN KEY (umpire_3_id) REFERENCES ipl.umpires(umpire_id) ON DELETE SET NULL;

-- 10. Toss Details
ALTER TABLE ipl.toss_details
    ADD CONSTRAINT fk_toss_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_toss_winner FOREIGN KEY (toss_winner_id) REFERENCES ipl.teams(team_id) ON DELETE RESTRICT,
    ADD CONSTRAINT chk_toss_decision CHECK (toss_decision IN ('bat', 'field'));

-- 11. Weather Conditions
ALTER TABLE ipl.weather_conditions
    ADD CONSTRAINT fk_weather_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT chk_weather_temp CHECK (temperature_c IS NULL OR (temperature_c BETWEEN -10 AND 60)),
    ADD CONSTRAINT chk_weather_humidity CHECK (humidity_percent IS NULL OR (humidity_percent BETWEEN 0 AND 100));

-- 12. Ball By Ball Deliveries
ALTER TABLE ipl.ball_by_ball_deliveries
    ADD CONSTRAINT fk_deliveries_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_deliveries_batsman FOREIGN KEY (batsman_id) REFERENCES ipl.players(player_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_deliveries_striker FOREIGN KEY (non_striker_id) REFERENCES ipl.players(player_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_deliveries_bowler FOREIGN KEY (bowler_id) REFERENCES ipl.players(player_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_deliveries_dismissed FOREIGN KEY (dismissed_player_id) REFERENCES ipl.players(player_id) ON DELETE SET NULL,
    ADD CONSTRAINT fk_deliveries_fielder FOREIGN KEY (fielder_id) REFERENCES ipl.players(player_id) ON DELETE SET NULL,
    ADD CONSTRAINT chk_deliveries_innings CHECK (innings BETWEEN 1 AND 4),
    ADD CONSTRAINT chk_deliveries_over CHECK (over_num BETWEEN 0 AND 19),
    ADD CONSTRAINT chk_deliveries_ball CHECK (ball_num BETWEEN 1 AND 25),
    ADD CONSTRAINT chk_deliveries_runs CHECK (runs_batsman >= 0 AND runs_extras >= 0 AND runs_total >= 0);

-- 13. Batting Statistics
ALTER TABLE ipl.batting_statistics
    ADD CONSTRAINT fk_batting_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_batting_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT uq_batting_player_match UNIQUE (player_id, match_id),
    ADD CONSTRAINT chk_batting_runs CHECK (runs_scored >= 0),
    ADD CONSTRAINT chk_batting_balls CHECK (balls_faced >= 0),
    ADD CONSTRAINT chk_batting_fours CHECK (fours >= 0),
    ADD CONSTRAINT chk_batting_sixes CHECK (sixes >= 0),
    ADD CONSTRAINT chk_batting_sr CHECK (strike_rate >= 0);

-- 14. Bowling Statistics
ALTER TABLE ipl.bowling_statistics
    ADD CONSTRAINT fk_bowling_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_bowling_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT uq_bowling_player_match UNIQUE (player_id, match_id),
    ADD CONSTRAINT chk_bowling_overs CHECK (overs_bowled >= 0),
    ADD CONSTRAINT chk_bowling_runs CHECK (runs_conceded >= 0),
    ADD CONSTRAINT chk_bowling_wickets CHECK (wickets_taken >= 0),
    ADD CONSTRAINT chk_bowling_maidens CHECK (maiden_overs >= 0),
    ADD CONSTRAINT chk_bowling_econ CHECK (economy >= 0);

-- 15. Fielding Statistics
ALTER TABLE ipl.fielding_statistics
    ADD CONSTRAINT fk_fielding_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_fielding_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT uq_fielding_player_match UNIQUE (player_id, match_id),
    ADD CONSTRAINT chk_fielding_catches CHECK (catches >= 0),
    ADD CONSTRAINT chk_fielding_runouts CHECK (run_outs >= 0),
    ADD CONSTRAINT chk_fielding_stumpings CHECK (stumpings >= 0);

-- 16. Player Match Statistics
ALTER TABLE ipl.player_match_statistics
    ADD CONSTRAINT fk_pmstats_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_pmstats_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_pmstats_teams FOREIGN KEY (team_id) REFERENCES ipl.teams(team_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_pmstats_roles FOREIGN KEY (role_id) REFERENCES ipl.player_roles(role_id) ON DELETE SET NULL,
    ADD CONSTRAINT uq_pmstats_player_match UNIQUE (player_id, match_id);

-- 17. Player Career Statistics
ALTER TABLE ipl.player_career_statistics
    ADD CONSTRAINT fk_career_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT chk_career_matches CHECK (matches_played >= 0);

-- 18. Team Statistics
ALTER TABLE ipl.team_statistics
    ADD CONSTRAINT fk_teamstats_teams FOREIGN KEY (team_id) REFERENCES ipl.teams(team_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_teamstats_seasons FOREIGN KEY (season_id) REFERENCES ipl.seasons(season_id) ON DELETE CASCADE,
    ADD CONSTRAINT chk_teamstats_played CHECK (matches_played >= 0),
    ADD CONSTRAINT chk_teamstats_won CHECK (matches_won >= 0),
    ADD CONSTRAINT chk_teamstats_lost CHECK (matches_lost >= 0),
    ADD CONSTRAINT chk_teamstats_points CHECK (points >= 0);

-- 19. Venue Statistics
ALTER TABLE ipl.venue_statistics
    ADD CONSTRAINT fk_venuestats_venues FOREIGN KEY (venue_id) REFERENCES ipl.venues(venue_id) ON DELETE CASCADE;

-- 20. Fantasy Scores
ALTER TABLE ipl.fantasy_scores
    ADD CONSTRAINT fk_fantasy_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_fantasy_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE;

-- 21. Awards
ALTER TABLE ipl.awards
    ADD CONSTRAINT fk_awards_seasons FOREIGN KEY (season_id) REFERENCES ipl.seasons(season_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_awards_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE;

-- 22. Player Auction History
ALTER TABLE ipl.player_auction_history
    ADD CONSTRAINT fk_auction_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_auction_seasons FOREIGN KEY (season_id) REFERENCES ipl.seasons(season_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_auction_teams FOREIGN KEY (team_id) REFERENCES ipl.teams(team_id) ON DELETE RESTRICT,
    ADD CONSTRAINT chk_auction_price CHECK (price_in_crores >= 0.0);

-- 23. Injuries
ALTER TABLE ipl.injuries
    ADD CONSTRAINT fk_injuries_players FOREIGN KEY (player_id) REFERENCES ipl.players(player_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_injuries_seasons FOREIGN KEY (season_id) REFERENCES ipl.seasons(season_id) ON DELETE RESTRICT;

-- 24. Partnerships
ALTER TABLE ipl.partnerships
    ADD CONSTRAINT fk_partnerships_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_partnerships_player1 FOREIGN KEY (batsman_1_id) REFERENCES ipl.players(player_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_partnerships_player2 FOREIGN KEY (batsman_2_id) REFERENCES ipl.players(player_id) ON DELETE RESTRICT,
    ADD CONSTRAINT chk_partnerships_runs1 CHECK (runs_batsman_1 >= 0),
    ADD CONSTRAINT chk_partnerships_runs2 CHECK (runs_batsman_2 >= 0),
    ADD CONSTRAINT chk_partnerships_extras CHECK (runs_extras >= 0),
    ADD CONSTRAINT chk_partnerships_total CHECK (runs_total >= 0);

-- 25. Powerplay Summary
ALTER TABLE ipl.powerplay_summary
    ADD CONSTRAINT fk_powerplay_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT chk_powerplay_innings CHECK (innings BETWEEN 1 AND 2),
    ADD CONSTRAINT chk_powerplay_runs CHECK (runs >= 0),
    ADD CONSTRAINT chk_powerplay_wickets CHECK (wickets >= 0);

-- 26. Death Over Summary
ALTER TABLE ipl.death_over_summary
    ADD CONSTRAINT fk_deathover_matches FOREIGN KEY (match_id) REFERENCES ipl.matches(match_id) ON DELETE CASCADE,
    ADD CONSTRAINT chk_deathover_innings CHECK (innings BETWEEN 1 AND 2),
    ADD CONSTRAINT chk_deathover_runs CHECK (runs >= 0),
    ADD CONSTRAINT chk_deathover_wickets CHECK (wickets >= 0);
