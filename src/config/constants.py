"""
Project-wide constants for the IPL Analytics Platform.
Includes team mappings, valid seasons, schema definitions, and constant values.
"""

# Valid IPL Seasons (2008 to current year)
VALID_SEASONS = [str(year) for year in range(2008, 2027)]

# Standard IPL Team names (including historical / defunct teams for analysis)
IPL_TEAMS = {
    "CSK": "Chennai Super Kings",
    "MI": "Mumbai Indians",
    "RCB": "Royal Challengers Bengaluru", # Formally Royal Challengers Bangalore
    "KKR": "Kolkata Knight Riders",
    "SRH": "Sunrisers Hyderabad",
    "DC": "Delhi Capitals", # Formally Delhi Daredevils
    "PBKS": "Punjab Kings", # Formally Kings XI Punjab
    "RR": "Rajasthan Royals",
    "LSG": "Lucknow Super Giants",
    "GT": "Gujarat Titans",
    # Defunct teams
    "RPS": "Rising Pune Supergiant",
    "GL": "Gujarat Lions",
    "PW": "Pune Warriors",
    "KXP": "Kings XI Punjab",
    "DD": "Delhi Daredevils",
    "DEC": "Deccan Chargers",
    "KTK": "Kochi Tuskers Kerala",
}

# Standard Date Formats
DATE_FORMAT_ISO = "%Y-%m-%d"
DATE_FORMAT_SLASH = "%d/%m/%Y"
DATE_FORMAT_DISPLAY = "%B %d, %Y"

# Database Constants
SCHEMA_NAME = "ipl"
TABLE_MATCHES = "matches"
TABLE_DELIVERIES = "deliveries"
TABLE_TEAMS = "teams"
TABLE_PLAYERS = "players"

# Raw Data Column Names mapping to clean names
RAW_MATCHES_COLUMNS = {
    "id": "match_id",
    "season": "season",
    "city": "city",
    "date": "match_date",
    "team1": "team_1",
    "team2": "team_2",
    "toss_winner": "toss_winner",
    "toss_decision": "toss_decision",
    "result": "result",
    "dl_applied": "is_dl_applied",
    "winner": "winner",
    "win_by_runs": "win_by_runs",
    "win_by_wickets": "win_by_wickets",
    "player_of_match": "player_of_match",
    "venue": "venue",
    "umpire1": "umpire_1",
    "umpire2": "umpire_2",
    "umpire3": "umpire_3"
}
