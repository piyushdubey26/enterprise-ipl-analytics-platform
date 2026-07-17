# Power BI Setup & Modeling Guide

This document describes how to connect the PostgreSQL database to Power BI, map the dimensional model, and optimize rendering speeds.

---

## 🔌 PostgreSQL Connection Parameters

Power BI Desktop connects to the database via the PostgreSQL native connector:

1. In Power BI, select **Get Data -> Database -> PostgreSQL database**.
2. **Server**: `localhost:5432` (or the IP address of your PostgreSQL Docker host).
3. **Database**: `ipl_analytics` (or the database configured in your `.env` settings).
4. **Data Connectivity Mode**: 
   - **Import**: Recommended for faster visual rendering and complex DAX checks (requires scheduled refresh).
   - **DirectQuery**: Best for real-time live data queries (limits some DAX operations).

---

## 📐 Star Schema Dimensional Model

Design relationships as a Star Schema to maximize performance and avoid ambiguous routing:

```mermaid
erDiagram
    MATCHES ||--o{ BATTING_STATISTICS : match_id
    MATCHES ||--o{ BOWLING_STATISTICS : match_id
    PLAYERS ||--o{ BATTING_STATISTICS : player_id
    PLAYERS ||--o{ BOWLING_STATISTICS : player_id
    TEAMS ||--o{ MATCHES : team_id
    VENUES ||--o{ MATCHES : venue_id
    SEASONS ||--o{ MATCHES : season_id
```

### Table Mappings
- **Fact Tables**:
  - `ipl.ball_by_ball_deliveries` (granular logs)
  - `ipl.batting_statistics` (innings batsman aggregates)
  - `ipl.bowling_statistics` (innings bowler aggregates)
  - `ipl.fantasy_scores` (innings fantasy scores)
- **Dimension Tables**:
  - `ipl.players` (player profiles)
  - `ipl.teams` (franchise profiles)
  - `ipl.venues` (stadium details)
  - `ipl.seasons` (yearly calendars)

### Cardinality Configurations
- Connect all dimensions to facts using **1-to-Many (1:*)** relationships.
- Cross-filter direction must be set to **Single** (Dimension filters Fact) to prevent circular visual dependencies.

---

## ⚡ Performance Optimization Recommendations

1. **Avoid Calculated Columns in Fact Tables**: Calculate columns upstream in SQL views or write them as DAX measures to keep file sizes small.
2. **Aggregations**: If using `ball_by_ball_deliveries` in Import mode, construct pre-aggregated tables in PostgreSQL for general visualizations.
3. **Disable Auto Date/Time**: Navigate to **File -> Options -> Data Load** and uncheck **Auto date/time** to prevent Power BI from creating hidden date tables, which inflate memory usage.
