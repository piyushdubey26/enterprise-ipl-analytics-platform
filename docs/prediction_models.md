# Prediction Inference & Recommendation Manual

This manual documents the inference pipeline and fantasy recommendation logic in `src/prediction/predictor.py`.

---

## 🔮 Inference Workflows

### 1. In-Play Win Probability
Predicts real-time team win probabilities during live matches using dynamic context:
- **Inputs**: Running score, wickets lost, overs completed, required targets.
- **Model Output**: Probability score \([0.0, 1.0]\) representing the chasing team's probability of success.

---

## 🏆 Dream11 Recommendation Engine

The recommendation engine automates line-up selection using 4 distinct strategies:

### 1. Captain & Vice-Captain Suggestions
Matches are parsed to identify the top 2 players with the highest predicted fantasy scores:
\[Captain = \max(Score_{predicted})\]
\[Vice\_Captain = \text{second\_max}(Score_{predicted})\]

### 2. Budget Picks
Identifies players offering the highest value per crore spent:
\[Value\_Index = \frac{Score_{predicted}}{\text{Auction Price (in Crores)}}\]
The top 3 players with the highest Value Index are recommended.

### 3. Differential Picks
Identifies high-consistency, low-cost options:
- **Criteria**: Price \(\le 5.0\) Crores.
- **Sorting**: Ranked descending by consistency rating.
- **Purpose**: Helps fantasy users find low-ownership players to gain a competitive edge.
