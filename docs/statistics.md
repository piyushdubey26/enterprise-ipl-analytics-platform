# IPL Analytics Platform: Statistical Analysis Manual

This document details the scientific statistics, hypothesis testing parameters, and regression models implemented in `src/analytics/statistics.py`.

---

## 🔬 Hypothesis Testing Framework

### 1. Two-Sample Independent T-Test
- **Objective**: Compare whether the average runs scored by two batsmen (or average economy of two bowlers) differ significantly.
- **Null Hypothesis (\(H_0\))**: \(\mu_A = \mu_B\) (The means of both samples are identical).
- **Alternative Hypothesis (\(H_1\))**: \(\mu_A \neq \mu_B\) (The means differ significantly).
- **Implementation**: Welch's T-Test (does not assume equal variance):
  \[t = \frac{\bar{X}_1 - \bar{X}_2}{\sqrt{\frac{s_1^2}{n_1} + \frac{s_2^2}{n_2}}}\]
- **Decision Rule**: Reject \(H_0\) if the calculated \(p\)-value is less than **0.05** (95% confidence level).

---

### 2. Chi-Square Test of Independence
- **Objective**: Test if categorical parameters (e.g., toss decision) are independent of matches environmental factors (e.g., home venue city).
- **Null Hypothesis (\(H_0\))**: Categorical parameters are independent.
- **Alternative Hypothesis (\(H_1\))**: Categorical parameters are dependent.
- **Implementation**: Contingency table evaluation:
  \[\chi^2 = \sum \frac{(O - E)^2}{E}\]
  Where:
  - \(O\) represents observed cell counts.
  - \(E\) represents expected cell counts.

---

### 3. One-Way ANOVA (Analysis of Variance)
- **Objective**: Check if batsman scoring averages differ significantly across 3 or more batting positions (e.g. Opener vs Position 3 vs Finisher).
- **Null Hypothesis (\(H_0\))**: \(\mu_1 = \mu_2 = \mu_3 = \dots\) (All position averages are identical).
- **Alternative Hypothesis (\(H_1\))**: At least one position average differs significantly.
- **Implementation**: F-statistic calculation comparing variance between groups to variance within groups.

---

### 4. Simple Linear Regression
- **Objective**: Model the linear relationship between match metrics (e.g., predicting total innings score based on wickets lost in powerplay).
- **Formula**:
  \[y = \beta_0 + \beta_1 x + \epsilon\]
  Where:
  - \(y\) is the dependent variable (e.g., innings score).
  - \(x\) is the independent predictor (e.g., wickets lost).
  - \(\beta_0\) is the intercept.
  - \(\beta_1\) is the regression coefficient.
- **Goodness of Fit**: Evaluated using the Coefficient of Determination (\(R^2\)), indicating the proportion of variance explained by the predictor.
