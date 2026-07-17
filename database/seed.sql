-- ============================================================================
-- IPL Analytics Platform Database Seed Data
-- Pre-populates core configuration lookup tables.
-- ============================================================================

-- 1. Seed Countries
INSERT INTO ipl.countries (country_name) VALUES
('India'),
('Australia'),
('South Africa'),
('West Indies'),
('England'),
('New Zealand'),
('Sri Lanka'),
('Afghanistan'),
('Bangladesh'),
('Zimbabwe')
ON CONFLICT (country_name) DO NOTHING;

-- 2. Seed Player Roles
INSERT INTO ipl.player_roles (role_name) VALUES
('Batsman'),
('Bowler'),
('All-Rounder'),
('Wicketkeeper')
ON CONFLICT (role_name) DO NOTHING;

-- 3. Seed Cities (assuming Country India has ID 1)
INSERT INTO ipl.cities (city_name, country_id) VALUES
('Mumbai', 1),
('Bengaluru', 1),
('Chennai', 1),
('Kolkata', 1),
('Hyderabad', 1),
('Delhi', 1),
('Jaipur', 1),
('Mohali', 1),
('Ahmedabad', 1),
('Lucknow', 1),
('Pune', 1),
('Dharamshala', 1)
ON CONFLICT DO NOTHING;

-- 4. Seed Venues
INSERT INTO ipl.venues (venue_name, city_id, capacity) VALUES
('Wankhede Stadium', 1, 33000),
('M. Chinnaswamy Stadium', 2, 40000),
('M. A. Chidambaram Stadium', 3, 50000),
('Eden Gardens', 4, 68000),
('Rajiv Gandhi International Cricket Stadium', 5, 55000),
('Arun Jaitley Stadium', 6, 41000),
('Sawai Mansingh Stadium', 7, 30000),
('Punjab Cricket Association IS Bindra Stadium', 8, 26000),
('Narendra Modi Stadium', 9, 132000),
('Bharat Ratna Shri Atal Bihari Vajpayee Ekana Cricket Stadium', 10, 50000),
('Maharashtra Cricket Association Stadium', 11, 37000),
('Himachal Pradesh Cricket Association Stadium', 12, 23000)
ON CONFLICT DO NOTHING;

-- 5. Seed Seasons (2008 to 2026)
INSERT INTO ipl.seasons (season_id, start_date, end_date) VALUES
('2008', '2008-04-18', '2008-06-01'),
('2009', '2009-04-18', '2009-05-24'),
('2010', '2010-03-12', '2010-04-25'),
('2011', '2011-04-08', '2011-05-28'),
('2012', '2012-04-04', '2012-05-27'),
('2013', '2013-04-03', '2013-05-26'),
('2014', '2014-04-16', '2014-06-01'),
('2015', '2015-04-08', '2015-05-24'),
('2016', '2016-04-09', '2016-05-29'),
('2017', '2017-04-05', '2017-05-21'),
('2018', '2018-04-07', '2018-05-27'),
('2019', '2019-03-23', '2019-05-12'),
('2020', '2020-09-19', '2020-11-10'),
('2021', '2021-04-09', '2021-10-15'),
('2022', '2022-03-26', '2022-05-29'),
('2023', '2023-03-31', '2023-05-29'),
('2024', '2024-03-22', '2024-05-26'),
('2025', '2025-03-21', '2025-05-25'),
('2026', '2026-03-20', '2026-05-24')
ON CONFLICT (season_id) DO NOTHING;

-- 6. Seed Teams
INSERT INTO ipl.teams (team_name, team_abbr, home_venue_id) VALUES
('Chennai Super Kings', 'CSK', 3),
('Mumbai Indians', 'MI', 1),
('Royal Challengers Bengaluru', 'RCB', 2),
('Kolkata Knight Riders', 'KKR', 4),
('Sunrisers Hyderabad', 'SRH', 5),
('Delhi Capitals', 'DC', 6),
('Punjab Kings', 'PBKS', 8),
('Rajasthan Royals', 'RR', 7),
('Lucknow Super Giants', 'LSG', 10),
('Gujarat Titans', 'GT', 9)
ON CONFLICT (team_name) DO NOTHING;

-- 7. Seed Umpires
INSERT INTO ipl.umpires (umpire_name, country_id) VALUES
('Anil Chaudhary', 1),
('Nitin Menon', 1),
('Kumar Dharmasena', 7),
('Richard Illingworth', 5),
('Chris Gaffaney', 6),
('Paul Reiffel', 2),
('Rod Tucker', 2),
('Bruce Oxenford', 2)
ON CONFLICT (umpire_name) DO NOTHING;
