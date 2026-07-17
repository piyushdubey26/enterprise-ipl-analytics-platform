-- ============================================================================
-- IPL Analytics Platform Schema Definition
-- Contains base table structures for 28 normalized entities.
-- Schema: ipl
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS ipl;

-- 1. Countries
CREATE TABLE IF NOT EXISTS ipl.countries (
    country_id SERIAL PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Cities
CREATE TABLE IF NOT EXISTS ipl.cities (
    city_id SERIAL PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL,
    country_id INT NOT NULL
);

-- 3. Venues
CREATE TABLE IF NOT EXISTS ipl.venues (
    venue_id SERIAL PRIMARY KEY,
    venue_name VARCHAR(255) NOT NULL,
    city_id INT NOT NULL,
    capacity INT
);

-- 4. Seasons
CREATE TABLE IF NOT EXISTS ipl.seasons (
    season_id VARCHAR(10) PRIMARY KEY,
    start_date DATE,
    end_date DATE,
    winner_team_id INT
);

-- 5. Teams
CREATE TABLE IF NOT EXISTS ipl.teams (
    team_id SERIAL PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    team_abbr VARCHAR(10) NOT NULL UNIQUE,
    home_venue_id INT
);

-- 6. Players
CREATE TABLE IF NOT EXISTS ipl.players (
    player_id SERIAL PRIMARY KEY,
    player_name VARCHAR(150) NOT NULL,
    dob DATE,
    batting_hand VARCHAR(50),
    bowling_style VARCHAR(100),
    country_id INT NOT NULL
);

-- 7. Player Roles
CREATE TABLE IF NOT EXISTS ipl.player_roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE -- e.g., Batsman, Bowler, All-Rounder, Wicketkeeper
);

-- 8. Captains
CREATE TABLE IF NOT EXISTS ipl.captains (
    captain_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    team_id INT NOT NULL,
    season_id VARCHAR(10) NOT NULL
);

-- 9. Umpires
CREATE TABLE IF NOT EXISTS ipl.umpires (
    umpire_id SERIAL PRIMARY KEY,
    umpire_name VARCHAR(150) NOT NULL UNIQUE,
    country_id INT NOT NULL
);

-- 10. Matches
CREATE TABLE IF NOT EXISTS ipl.matches (
    match_id INT PRIMARY KEY, -- standard matches match_id
    season_id VARCHAR(10) NOT NULL,
    match_date DATE NOT NULL,
    venue_id INT NOT NULL,
    team_1_id INT NOT NULL,
    team_2_id INT NOT NULL,
    result_type VARCHAR(50), -- runs, wickets, tie, no result
    win_margin INT,
    winner_id INT,
    player_of_match_id INT
);

-- 11. Match Officials
CREATE TABLE IF NOT EXISTS ipl.match_officials (
    match_official_id SERIAL PRIMARY KEY,
    match_id INT NOT NULL,
    umpire_1_id INT,
    umpire_2_id INT,
    umpire_3_id INT,
    referee_name VARCHAR(150)
);

-- 12. Toss Details
CREATE TABLE IF NOT EXISTS ipl.toss_details (
    match_id INT PRIMARY KEY,
    toss_winner_id INT NOT NULL,
    toss_decision VARCHAR(10) NOT NULL -- bat or field
);

-- 13. Weather Conditions
CREATE TABLE IF NOT EXISTS ipl.weather_conditions (
    match_id INT PRIMARY KEY,
    temperature_c DECIMAL(4, 2),
    humidity_percent INT,
    description VARCHAR(255) -- Sunny, Rainy, Overcast, etc.
);

-- 14. Ball By Ball Deliveries
CREATE TABLE IF NOT EXISTS ipl.ball_by_ball_deliveries (
    delivery_id BIGSERIAL PRIMARY KEY,
    match_id INT NOT NULL,
    innings INT NOT NULL,
    over_num INT NOT NULL,
    ball_num INT NOT NULL,
    batsman_id INT NOT NULL,
    non_striker_id INT NOT NULL,
    bowler_id INT NOT NULL,
    runs_batsman INT NOT NULL DEFAULT 0,
    runs_extras INT NOT NULL DEFAULT 0,
    runs_total INT NOT NULL DEFAULT 0,
    extra_type VARCHAR(50), -- wides, noballs, byes, legbyes, penalty
    is_wicket BOOLEAN NOT NULL DEFAULT FALSE,
    dismissal_kind VARCHAR(100), -- caught, bowled, lbw, run out, stumped, etc.
    dismissed_player_id INT,
    fielder_id INT
);

-- 15. Batting Statistics
CREATE TABLE IF NOT EXISTS ipl.batting_statistics (
    stat_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    match_id INT NOT NULL,
    runs_scored INT NOT NULL DEFAULT 0,
    balls_faced INT NOT NULL DEFAULT 0,
    fours INT NOT NULL DEFAULT 0,
    sixes INT NOT NULL DEFAULT 0,
    strike_rate DECIMAL(6, 2) DEFAULT 0.00
);

-- 16. Bowling Statistics
CREATE TABLE IF NOT EXISTS ipl.bowling_statistics (
    stat_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    match_id INT NOT NULL,
    overs_bowled DECIMAL(3, 1) NOT NULL DEFAULT 0.0,
    runs_conceded INT NOT NULL DEFAULT 0,
    wickets_taken INT NOT NULL DEFAULT 0,
    maiden_overs INT NOT NULL DEFAULT 0,
    economy DECIMAL(4, 2) DEFAULT 0.00
);

-- 17. Fielding Statistics
CREATE TABLE IF NOT EXISTS ipl.fielding_statistics (
    stat_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    match_id INT NOT NULL,
    catches INT NOT NULL DEFAULT 0,
    run_outs INT NOT NULL DEFAULT 0,
    stumpings INT NOT NULL DEFAULT 0
);

-- 18. Player Match Statistics
CREATE TABLE IF NOT EXISTS ipl.player_match_statistics (
    player_match_stat_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    match_id INT NOT NULL,
    team_id INT NOT NULL,
    role_id INT,
    is_impact_player BOOLEAN DEFAULT FALSE
);

-- 19. Player Career Statistics
CREATE TABLE IF NOT EXISTS ipl.player_career_statistics (
    player_id INT PRIMARY KEY,
    matches_played INT DEFAULT 0,
    total_runs INT DEFAULT 0,
    total_balls_faced INT DEFAULT 0,
    batting_average DECIMAL(5, 2) DEFAULT 0.00,
    batting_strike_rate DECIMAL(6, 2) DEFAULT 0.00,
    total_wickets INT DEFAULT 0,
    total_runs_conceded INT DEFAULT 0,
    total_balls_bowled INT DEFAULT 0,
    bowling_average DECIMAL(5, 2) DEFAULT 0.00,
    bowling_economy DECIMAL(4, 2) DEFAULT 0.00,
    catches_taken INT DEFAULT 0,
    stumpings_made INT DEFAULT 0
);

-- 20. Team Statistics
CREATE TABLE IF NOT EXISTS ipl.team_statistics (
    team_id INT NOT NULL,
    season_id VARCHAR(10) NOT NULL,
    matches_played INT DEFAULT 0,
    matches_won INT DEFAULT 0,
    matches_lost INT DEFAULT 0,
    points INT DEFAULT 0,
    net_run_rate DECIMAL(5, 3) DEFAULT 0.000,
    PRIMARY KEY (team_id, season_id)
);

-- 21. Venue Statistics
CREATE TABLE IF NOT EXISTS ipl.venue_statistics (
    venue_id INT PRIMARY KEY,
    matches_played INT DEFAULT 0,
    avg_first_innings_score DECIMAL(5, 2) DEFAULT 0.0,
    avg_second_innings_score DECIMAL(5, 2) DEFAULT 0.0,
    won_batting_first INT DEFAULT 0,
    won_fielding_first INT DEFAULT 0
);

-- 22. Fantasy Scores
CREATE TABLE IF NOT EXISTS ipl.fantasy_scores (
    match_id INT NOT NULL,
    player_id INT NOT NULL,
    points INT DEFAULT 0,
    PRIMARY KEY (match_id, player_id)
);

-- 23. Awards
CREATE TABLE IF NOT EXISTS ipl.awards (
    award_id SERIAL PRIMARY KEY,
    season_id VARCHAR(10) NOT NULL,
    award_type VARCHAR(100) NOT NULL, -- e.g., Orange Cap, Purple Cap, MVP, Emerging Player
    player_id INT NOT NULL
);

-- 24. Player Auction History
CREATE TABLE IF NOT EXISTS ipl.player_auction_history (
    auction_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    season_id VARCHAR(10) NOT NULL,
    team_id INT NOT NULL,
    price_in_crores DECIMAL(5, 2) NOT NULL,
    status VARCHAR(50) NOT NULL -- Sold, Unsold, Retained
);

-- 25. Injuries
CREATE TABLE IF NOT EXISTS ipl.injuries (
    injury_id SERIAL PRIMARY KEY,
    player_id INT NOT NULL,
    season_id VARCHAR(10) NOT NULL,
    injury_date DATE NOT NULL,
    description VARCHAR(255),
    status VARCHAR(50) NOT NULL -- Active, Recovered, Ruled Out
);

-- 26. Partnerships
CREATE TABLE IF NOT EXISTS ipl.partnerships (
    partnership_id SERIAL PRIMARY KEY,
    match_id INT NOT NULL,
    innings INT NOT NULL,
    batsman_1_id INT NOT NULL,
    batsman_2_id INT NOT NULL,
    runs_batsman_1 INT DEFAULT 0,
    runs_batsman_2 INT DEFAULT 0,
    runs_extras INT DEFAULT 0,
    runs_total INT DEFAULT 0
);

-- 27. Powerplay Summary
CREATE TABLE IF NOT EXISTS ipl.powerplay_summary (
    match_id INT NOT NULL,
    innings INT NOT NULL,
    runs INT DEFAULT 0,
    wickets INT DEFAULT 0,
    PRIMARY KEY (match_id, innings)
);

-- 28. Death Over Summary
CREATE TABLE IF NOT EXISTS ipl.death_over_summary (
    match_id INT NOT NULL,
    innings INT NOT NULL,
    runs INT DEFAULT 0,
    wickets INT DEFAULT 0,
    PRIMARY KEY (match_id, innings)
);

-- 29. Audit Logs (For audit triggers)
CREATE TABLE IF NOT EXISTS ipl.audit_logs (
    audit_id BIGSERIAL PRIMARY KEY,
    table_name VARCHAR(100) NOT NULL,
    operation VARCHAR(20) NOT NULL, -- INSERT, UPDATE, DELETE
    changed_by VARCHAR(100) DEFAULT CURRENT_USER,
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    old_data JSONB,
    new_data JSONB
);
