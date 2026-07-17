# Technical Specification Document

This document lists the system components, data schemas, and mathematical equations.

---

## 🏛️ System Components

```
+------------------+     +-------------------+     +------------------+
|   ETL Pipeline   | --> |   PostgreSQL 16   | <-- |  Cricket Engine  |
|  (Clean/Ingest)  |     |   (28 Tables)     |     | (Vectorized Math)|
+------------------+     +-------------------+     +------------------+
                                  ^                         |
                                  |                         v
                         +------------------+      +------------------+
                         |    AI Copilot    | <--- | XGBoost Models   |
                         | (RAG, Jaccard)   |      | (Classification) |
                         +------------------+      +------------------+
```

---

## 🧮 Core Analytical Equations

### 1. Batting Consistency Index
Evaluates scoring reliability relative to dot-ball percentages:
\[Consistency_{Batting} = \frac{Average}{DotBall\% + 1}\]

### 2. Bowling Pressure Index
Measures run conservation and pressure creation:
\[Pressure_{Bowling} = \frac{DotBall\%}{Economy + 1}\]
