# IPL Enterprise SQL Analytics Engine Documentation

This document describes the analytical layer designed for the **IPL Analytics Platform**, detailing the business objectives, structure, and optimization patterns for the 150+ SQL queries.

---

## 🗂️ SQL File Directory Index

The SQL files under `database/analytics/` are segmented by sports performance metrics and business analysis categories:

| File Name | Primary Analytical Focus | Key Advanced Concepts Used |
| :--- | :--- | :--- |
| **`01_player_analytics.sql`** | Consistency indexes, milestone conversions, all-rounder metrics | CTEs, Standard Deviation, NTILE Tiers |
| **`02_team_analytics.sql`** | Rivalry head-to-heads, toss winner success, rolling performance | Window functions, CUBE Grouping |
| **`03_batting_analytics.sql`** | Boundary rates, dot-ball metrics, openers vs finishers | Sequence checking, string normalizations |
| **`04_bowling_analytics.sql`** | Econ filters, powerplay/death specialties, spin vs pace | CASE aggregates, style partitions |
| **`05_fielding_analytics.sql`** | Wicketkeeper stands, catches, run out throw involvements | Grouping sets, lag indicators |
| **`06_captain_analytics.sql`** | Win ratios by toss decisions, defensive captains, YoY change | Window delta, self joins, CUBE |
| **`07_venue_analytics.sql`** | Ground difficulty indexes, scoring innings variations, dew effect | Multi-table joins, weather checks |
| **`08_match_analytics.sql`** | Record run-chases, low-score defenses, tie super-overs | Combined aggregates, sorting |
| **`09_season_analytics.sql`** | Yearly benchmarks, runs/wickets inflation, emerging players | Row numbers, YoY rolling calculations |
| **`10_powerplay_analytics.sql`** | Powerplay run rates, opener strike rates, early wicket impact | Innings filters, overs range check |
| **`11_death_over_analytics.sql`** | Death overs hitters, econ rates, late wicket chances | Death over range check, ratios |
| **`12_partnership_analytics.sql`** | Century stands, batting pair frequencies, wicket recovery | Composite maps, multi-joining |
| **`13_fantasy_analytics.sql`** | Fantasy rankings, points per crore ROI, reliability indexes | Percentile ranks, NTILE tiers |
| **`14_business_kpis.sql`** | Platform summaries, league averages, seasonal competitive SD | Subqueries, overall counts |
| **`15_dashboard_queries.sql`** | Light widgets queries, Orange/Purple Caps, recent matches logs | Parametric inputs, tight limit clauses |

---

## 🚀 Optimization & Performance Indexing Guidelines

To execute these complex analytical queries against millions of rows (especially `ball_by_ball_deliveries`), apply the following indexing structure:

### 1. Partial Indexing on Wickets
Catches and bowling stats frequently filter on `is_wicket = TRUE`. Create a partial index to minimize index sizing:
```sql
CREATE INDEX idx_deliveries_wickets_partial 
ON ipl.ball_by_ball_deliveries(match_id) 
WHERE is_wicket = TRUE;
```

### 2. Multi-column Composite Indexing
For over-phase analytics (Powerplay and Death overs), queries scan specific over ranges. Create composite indexes on match_id and over parameters:
```sql
CREATE INDEX idx_deliveries_match_over 
ON ipl.ball_by_ball_deliveries(match_id, over_num);
```

### 3. Case Insensitive Indexes
Name standardizations frequently check matching text lowercase. Create expression indexes:
```sql
CREATE INDEX idx_players_name_lower 
ON ipl.players (LOWER(player_name));
```

### 4. Avoiding Seq Scans
- Avoid `SELECT *` inside CTE subqueries; project only necessary PK/FK fields to maintain memory limits during joins.
- Use materialized views (e.g. `vw_player_career`) for slow aggregates and refresh them overnight.
