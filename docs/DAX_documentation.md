# Power BI DAX Measures Catalog

This catalog documents the reusable DAX measures required to build the IPL Analytics dashboards. Create these measures inside a dedicated `_Measures` table.

---

## 📊 Core Performance Measures

### 1. Batsman Strike Rate
Calculates the runs scored per 100 balls faced:
```dax
Batsman Strike Rate = 
DIVIDE(
    SUM(batting_statistics[runs_scored]),
    SUM(batting_statistics[balls_faced]),
    0
) * 100
```

### 2. Batting Average
Calculates runs scored per dismissal (out):
```dax
Batting Average = 
VAR TotalRuns = SUM(batting_statistics[runs_scored])
VAR Dismissals = COUNTROWS(FILTER(ball_by_ball_deliveries, ball_by_ball_deliveries[is_wicket] = TRUE() && ball_by_ball_deliveries[batsman_id] = SELECTEDVALUE(players[player_id])))
RETURN
DIVIDE(TotalRuns, IF(Dismissals = 0, 1, Dismissals), 0)
```

### 3. Bowler Economy Rate
Calculates runs conceded per over bowled (6 balls = 1 over):
```dax
Bowler Economy = 
VAR RunsConceded = SUM(bowling_statistics[runs_conceded])
VAR Overs = SUM(bowling_statistics[overs_bowled])
RETURN
DIVIDE(RunsConceded, Overs, 0)
```

---

## 📈 Time Intelligence & Rolling Averages

### 4. Running Total Runs
Accumulates batsman runs chronologically throughout a season:
```dax
Running Total Runs = 
CALCULATE(
    SUM(batting_statistics[runs_scored]),
    FILTER(
        ALLSELECTED(matches),
        matches[match_date] <= MAX(matches[match_date])
    )
)
```

### 5. Year-over-Year (YoY) Runs Growth
Measures the percentage change in total runs scored relative to the prior season:
```dax
YoY Runs Growth = 
VAR CurrentRuns = SUM(batting_statistics[runs_scored])
VAR PriorRuns = 
    CALCULATE(
        SUM(batting_statistics[runs_scored]),
        SAMEPERIODLASTYEAR(seasons[season_year])
    )
RETURN
DIVIDE(CurrentRuns - PriorRuns, PriorRuns, 0)
```

### 6. Rolling 5-Match Average Score
A moving average window of team scores to smooth out volatility:
```dax
Rolling 5-Match Avg Score = 
AVERAGEX(
    DATESINPERIOD(
        matches[match_date],
        LASTDATE(matches[match_date]),
        -5,
        DAY
    ),
    CALCULATE(SUM(ball_by_ball_deliveries[runs_total]), ball_by_ball_deliveries[innings] = 1)
)
```

---

## 🏆 Ranking & Advanced Insights

### 7. Orange Cap Player Rank
Dynamically ranks batsmen by seasonal runs scored:
```dax
Orange Cap Rank = 
RANKX(
    ALL(players[player_name]),
    SUM(batting_statistics[runs_scored]),
    ,
    DESC,
    Dense
)
```

### 8. Team Win Percentage
Calculates team match victories relative to total matches played:
```dax
Team Win % = 
DIVIDE(
    CALCULATE(COUNT(matches[match_id]), matches[winner_id] = SELECTEDVALUE(teams[team_id])),
    CALCULATE(COUNT(matches[match_id]), matches[team_1_id] = SELECTEDVALUE(teams[team_id]) || matches[team_2_id] = SELECTEDVALUE(teams[team_id])),
    0
)
```
