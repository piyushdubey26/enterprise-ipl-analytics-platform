# Performance Optimization Manual

This manual documents the platform performance optimizations, caching frameworks, parallel execution, and query tuning in Module 7.

---

## ⚡ Parallel Processing & Model Training

To prevent process starvation and speed up machine learning pipelines, the training pipeline leverages multi-threading:

### 1. XGBoost Parallelism
XGBoost automatically utilizes OpenMP multi-threading. In our pipeline, it runs natively on all available CPU cores:
- Set `n_jobs=-1` (or default multi-threading) in tree boosting processes to parallelize split evaluations across data subsets.

### 2. Scikit-learn Parallel Grid Search
Cross-validation metrics queries utilize `cross_val_score` or grid search wrappers configured with `n_jobs=-1` to evaluate fold scores concurrently.

---

## 🪵 Caching Framework (Redis & Memory Fallback)

To reduce database pressure, high-latency metrics queries are cached:

### 1. Key Namespace Conventions
- `dashboard_kpis`: High-level metrics counts.
- `analytics_batting_{limit}`: Batting leaderboards.
- `analytics_bowling_{limit}`: Bowling leaderboards.

### 2. Cache Invalidation
- Caches expire automatically via TTL (Time-To-Live) set to **300 seconds** (5 minutes).
- Triggering bulk imports (`POST /api/v1/import/{table}`) automatically executes `CacheService.clear()`, invalidating the entire cached database state to prevent stale dashboard readings.

---

## 📐 Query Tuning & Lazy Loading

1. **Lazy Loading Database Connections**: API session creation (`get_db`) yields connections on-demand. Database engines are not initialized globally until the first query is requested, reducing startup latency.
2. **CTE Structure**: Advanced SQL analytics queries project only required Primary/Foreign keys, preventing full-table sequence scans.
