# IPL Database Schema Documentation

This document describes the design of the normalized PostgreSQL database schema for the **IPL Analytics Platform**.

---

## 🗺️ Database Architecture Diagram

The diagram below details the structural layers of storage, staging, metrics, and logs:

```mermaid
flowchart TD
    subgraph Lookups [Lookup Configuration Entities]
        countries[countries]
        cities[cities]
        venues[venues]
        seasons[seasons]
        teams[teams]
        players[players]
        roles[player_roles]
        umpires[umpires]
    end

    subgraph MatchesCore [Match Core Operations]
        matches[matches]
        officials[match_officials]
        toss[toss_details]
        weather[weather_conditions]
    end

    subgraph Details [Ball-by-Ball Logs]
        deliveries[ball_by_ball_deliveries]
    end

    subgraph AnalyticsMetrics [Calculated Stats Layer]
        bat_stats[batting_statistics]
        bowl_stats[bowling_statistics]
        field_stats[fielding_statistics]
        career_stats[player_career_statistics]
        team_stats[team_statistics]
        venue_stats[venue_statistics]
        fantasy[fantasy_scores]
        partnerships[partnerships]
        pplay[powerplay_summary]
        death[death_over_summary]
    end

    subgraph Auditing
        audit[audit_logs]
    end

    countries --> cities
    cities --> venues
    venues --> teams
    seasons --> matches
    teams --> matches
    players --> matches
    matches --> officials
    matches --> toss
    matches --> weather
    matches --> deliveries
    deliveries --> bat_stats
    deliveries --> bowl_stats
    deliveries --> field_stats
    bat_stats --> career_stats
    bowl_stats --> career_stats
    field_stats --> career_stats
    matches --> team_stats
    matches --> venue_stats
    matches --> fantasy
    matches --> partnerships
    matches --> pplay
    matches --> death
```

---

## 🗃️ Entity Relationship (ER) Diagram

The relationships between key functional entities:

```mermaid
erDiagram
    countries ||--o{ cities : "contains"
    cities ||--o{ venues : "hosts"
    venues ||--o{ teams : "home ground"
    seasons ||--o{ matches : "scheduled in"
    teams ||--o{ matches : "competes"
    players ||--o{ matches : "player of match"
    matches ||--o{ ball_by_ball_deliveries : "logs"
    players ||--o{ ball_by_ball_deliveries : "bats/bowls"
    players ||--o{ player_career_statistics : "career aggregates"
    matches ||--o{ batting_statistics : "batting stats"
    matches ||--o{ bowling_statistics : "bowling stats"
    matches ||--o{ fielding_statistics : "fielding stats"
```

---

## 📋 Table Documentation

### 1. Lookup Configuration Tables
- **`countries`**: Catalog of countries representing players and officials origin.
- **`cities`**: Dynamic list of cities hosting matches (linked to country).
- **`venues`**: Cricket stadiums details including capacity (linked to city).
- **`seasons`**: Calendar info of seasons from 2008 to present, detailing dates and winner team.
- **`teams`**: Registry of IPL franchise teams, containing official names, abbreviations, and home venue keys.
- **`players`**: General player profiles including batting hand and bowling style.
- **`player_roles`**: Categorization of player capabilities (`Batsman`, `Bowler`, `All-Rounder`, `Wicketkeeper`).
- **`umpires`**: Officiating umpires and their national association references.

### 2. Match Core Tables
- **`matches`**: Details of scheduled fixtures including dates, teams, venues, result formats, margin, and MVP.
- **`match_officials`**: Maps field umpires, TV umpires, and match referee to fixtures.
- **`toss_details`**: Inherent details of toss wins and choice selection (`bat` or `field`).
- **`weather_conditions`**: Captures temperature, humidity, and forecast description per match.

### 3. Logging & Metrics
- **`ball_by_ball_deliveries`**: Massive logs cataloging detailed results of every legal and extra delivery bowled.
- **`batting_statistics`**: Performance breakdown of runs, balls, fours, sixes, and strike rate per batsman per match.
- **`bowling_statistics`**: Logs overs, runs conceded, maidens, wickets, and economy per bowler per match.
- **`fielding_statistics`**: Counts catches, stumpings, and run-outs per fielder per match.
- **`player_career_statistics`**: Dynamic, trigger-updated table summarizing complete careers.
- **`team_statistics`**: Standard standings repository for points, games won/lost, and Net Run Rate.
- **`fantasy_scores`**: Calculated fantasy points for players.
- **`awards`**: Orange and Purple Cap, MVP, and emerging player award histories.
- **`player_auction_history`**: Franchise buy pricing logs.
- **`injuries`**: Logs fitness states of players.
- **`partnerships`**: Tracks runs scored in partnerships.
- **`powerplay_summary` & `death_over_summary`**: Performance indicators per over-phase per match.
- **`audit_logs`**: Capture database DML logs dynamically.
