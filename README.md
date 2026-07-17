# 🏏 Enterprise IPL Analytics Platform

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Python Version](https://img.shields.io/badge/python-3.14-blue.svg)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.100%2B-green.svg)](https://fastapi.tiangolo.com/)
[![PostgreSQL](https://img.shields.io/badge/Postgres-16-blue.svg)](https://www.postgresql.org/)

An end-to-end, enterprise-grade data intelligence and analytics platform for Indian Premier League (IPL) cricket. This system combines normalized relational schemas, vectorized python analytics engines, ML models (XGBoost), and an AI-powered Copilot RAG assistant to deliver match winning decisions and visualizations.

---

## 🏛️ System Architecture

```mermaid
graph TD
    User[Client User / Dashboard] -->|HTTPS| Proxy[Nginx Proxy]
    Proxy -->|REST API| Gateway[FastAPI REST Server]
    Gateway -->|JWT Auth| Security[Security Interceptor]
    Gateway -->|Cache Lookup| Cache[Redis Cache]
    Gateway -->|In-Memory Vector| RAG[Local TF-IDF Vector Store]
    Gateway -->|Inference| ML[XGBoost Predictor]
    Gateway -->|Calculations| Engine[Advanced Cricket Engine]
    Gateway -->|Data Export| Report[PDF / PPTX Exporter]
    Engine -->|DB connection pool| Postgres[(PostgreSQL 16 Database)]
```

---

## ✨ Features Catalog

### 1. Advanced Cricket Analytics
- **Vectorized Metrics Engine**: Career batting consistency index, phase-wise strike rates (Powerplay, Middle, Death), bowling pressure index, and venue friendly ratings.
- **Normalized Schema**: A 28-table PostgreSQL schema optimized for star-schema reporting.

### 2. Machine Learning & Forecasting
- **XGBoost Classifier**: Forecasts match outcomes and live win probabilities.
- **XGBoost Regressor**: Forecasts player runs, wickets, and fantasy points.
- **Dream11 Selections**: Recommends captain, vice-captain, budget value selections, and low-ownership differential picks.

### 3. AI Decision Copilot
- **Natural Language Query**: Automatically translates questions into PostgreSQL queries.
- **TF-IDF Jaccard RAG**: Integrates local document archives with citations.
- **Prompt Injection Defense**: Sanitizes prompts and masks sensitive parameters.

### 4. Enterprise DevOps & Monitoring
- **Terraform IaC**: Multi-AZ RDS Postgres, ElastiCache Redis, and ECS.
- **Kubernetes Manifests**: Rolling Updates, HPA, StatefulSets, and PVC.
- **CI/CD pipeline**: Automated Poetry lints, pytests, and Docker buildx caches.
- **Telemetry**: Prometheus scraping target configuration with custom Grafana latency/RPS dashboards.

---

## 🚀 Quick Start Guide

### Local Development Setup
1. **Clone and Install Dependencies**:
   ```bash
   poetry install
   ```
2. **Start Local Docker Environment**:
   ```bash
   docker compose up -d --build
   ```
3. **Access Services**:
   - API Gateway: [http://localhost:8000/docs](http://localhost:8000/docs)
   - Prometheus Interface: [http://localhost:9090](http://localhost:9090)
