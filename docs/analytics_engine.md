# Advanced Cricket Analytics Engine Manual

This manual details the metrics, formulas, and indices calculated by the **Advanced Cricket Analytics Engine** inside `src/analytics/cricket_engine.py`.

---

## 🏏 Advanced Batting Metrics

### 1. Strike Rate by Phase
Calculated independently across overs blocks:
- **Powerplay (Overs 0-5)**:
  \[PP\_SR = \frac{\sum Runs_{PP}}{\sum Balls_{PP}} \times 100\]
- **Middle Overs (Overs 6-14)**:
  \[Mid\_SR = \frac{\sum Runs_{Mid}}{\sum Balls_{Mid}} \times 100\]
- **Death Overs (Overs 15-19)**:
  \[Death\_SR = \frac{\sum Runs_{Death}}{\sum Balls_{Death}} \times 100\]

### 2. Batting Impact Score
Combines batting volume, efficiency, and strike rate:
\[Impact_{Batting} = (TotalRuns \times 0.1) + (StrikeRate \times 0.4) + (Average \times 0.5)\]

---

## 🪃 Advanced Bowling Metrics

### 1. Pressure Index
Measures a bowler's pressure-generation capabilities based on dot balls and run conservation:
\[Pressure\_Index = \frac{DotBall\%}{Economy + 1}\]

### 2. Bowling Impact Score
Measures overall match-winning threat:
\[Impact_{Bowling} = (Wickets \times 5) + \frac{100}{Economy + 1} + \frac{100}{StrikeRate + 1}\]

---

## 🏟️ Venue Indices

### 1. Batting Friendly Index
Calculates a stadium's run-scoring friendly rating relative to the league maximum:
\[Friendly_{Batting} = \frac{AvgScore_{venue}}{\max(AvgScore_{all\_venues})}\]

### 2. Bowling Friendly Index
The inverse of the batting friendliness rating:
\[Friendly_{Bowling} = 1.00 - Friendly_{Batting}\]
