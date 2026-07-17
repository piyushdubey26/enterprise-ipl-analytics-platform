# IPL Analytics Platform: Feature Engineering Manual

This manual details the mathematical formulas, algorithms, and indices engineered in `src/analytics/feature_engineering.py`.

---

## 🧮 Mathematical Indices

### 1. Player Form Index (EMA)
The form index measures a player's recent form using an Exponential Moving Average (EMA) over the last \(N\) matches (default span is 5):
\[EMA_t = \alpha \cdot X_t + (1 - \alpha) \cdot EMA_{t-1}\]
Where:
- \(X_t\) represents the runs or fantasy points scored in the current match.
- \(\alpha\) is the smoothing factor: \(\alpha = \frac{2}{span + 1}\) (e.g. for a 5-match span, \(\alpha = 0.333\)).
- EMA assigns higher weight to recent performances while maintaining historical context.

---

### 2. Player Consistency Score
Consistency is measured using the **Inverse Coefficient of Variation (ICV)** of runs or wickets:
\[Consistency = \frac{\mu}{\sigma}\]
Where:
- \(\mu\) is the mean runs scored or wickets taken.
- \(\sigma\) is the standard deviation.
- A higher score indicates a batsman who consistently scores near their average, whereas a low score indicates volatile, boom-or-bust scorers.

---

### 3. Venue Difficulty Index
Measures pitch difficulty based on running total innings runs scored relative to league maxima:
\[Difficulty_{venue} = 1 - \frac{\text{Average Runs}_{venue}}{\max(\text{Average Runs}_{all\_venues})}\]
- A pitch scoring near the maximum league average has an index approaching **0.00** (flat, batting-friendly track).
- Pitch difficulty index approaching **1.00** represents slow, spin-friendly, or bowling-dominant tracks.

---

### 4. Win Probability Features
Computes in-play tracking parameters for match outcome predictions:
- **Current Run Rate (CRR)**:
  \[CRR = \frac{\text{Runs Scored}}{\text{Balls Bowled} / 6}\]
- **Required Run Rate (RRR)** (for Innings 2 chases):
  \[RRR = \frac{\text{Target} - \text{Runs Scored}}{\text{Balls Remaining} / 6}\]
- **Wickets Remaining**:
  \[Wickets_{rem} = 10 - Wickets_{lost}\]
- **Balls Remaining**:
  \[Balls_{rem} = 120 - Balls_{bowled}\]
