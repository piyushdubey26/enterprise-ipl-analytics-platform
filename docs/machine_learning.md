# Machine Learning Architecture & Pipelines

This document describes the training pipelines, feature engineering, and evaluation metrics implemented in `src/machine_learning/models.py`.

---

## ⚙️ Model Pipeline Infrastructure

```mermaid
graph TD
    Data[Cleaned DB Data] -->|Feature Extraction| Feats[Feature Matrix X, y]
    Feats -->|5-Fold split| CV[Cross-Validation Loop]
    CV -->|Fit Trees| Train[XGBoost Classifier / Regressor]
    Train -->|Out-of-Fold Inferences| Eval[ROC-AUC / R2 Scoring]
```

---

## 🛠️ Model Algorithms & Parameters

### 1. Match Winner Prediction
- **Model**: `XGBClassifier`
- **Objective**: Binary classification predicting home win (`1`) vs away win (`0`).
- **Hyperparameters**:
  - `n_estimators=100`
  - `max_depth=4`
  - `learning_rate=0.08`
- **Validation**: 5-Fold Cross Validation evaluated via **ROC-AUC** (Area Under the Receiver Operating Characteristic curve) to measure class separability.

---

### 2. Player Performance Regressor
- **Model**: `XGBRegressor`
- **Objective**: Multi-output regression predicting player runs, wickets, and fantasy points.
- **Hyperparameters**:
  - `n_estimators=100`
  - `max_depth=5`
  - `learning_rate=0.05`
- **Validation**: Evaluated using **R-squared (\(R^2\))** (coefficient of determination) and **Mean Squared Error (MSE)**.
