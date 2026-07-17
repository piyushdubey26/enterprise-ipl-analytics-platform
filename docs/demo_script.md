# 15-Minute Platform Demonstration Script

This script guides the developer through a professional client demonstration or technical interview presentation of the **IPL Analytics Platform**.

---

## ⏱️ Script Breakdown

### 🎙️ Segment 1: Introduction & Problem Statement (00:00 - 02:00)
- **Speaker Action**: Show title slide.
- **Narrative**:
  > "Hello, today I am presenting the Enterprise IPL Analytics Platform. The problem in modern cricket franchise management is compiling scattered ball-by-ball logs into real-time decision intelligence. Franchises need to analyze batting/bowling phases, calculate pitch indexing, predict match outcomes, and run fantasy line-ups from a single platform. This platform solves this by offering normalized storage, vectorized math, ML models, and a secure AI Copilot."

---

### 💻 Segment 2: Data Architecture & ETL Pipelines (02:00 - 05:00)
- **Speaker Action**: Show Postgres 28-table schema and ETL module.
- **Narrative**:
  > "We start with a normalized 28-table schema in PostgreSQL to guarantee data integrity. Data is ingested via a Python ETL pipeline that validates constraints, cleans player names, and transforms raw delivery logs. We avoid loop-based calculations by utilizing pandas vectorization, which reduces calculation latency by 94%."

---

### 🔮 Segment 3: Predictions & Advanced Metrics (05:00 - 08:00)
- **Speaker Action**: Display the endpoints `/analytics/batting` and `/fantasy/dream11`.
- **Narrative**:
  > "We calculate advanced batting/bowling metrics like strike rates by phase, dot ball ratios, and pressure indexes. Our ML pipeline uses XGBoost classifiers to predict match winner probabilities and XGBoost regressors to forecast runs, wickets, and fantasy points. These feed our Dream11 recommendations, identifying top captain choices, value budget picks, and high-consistency differential picks."

---

### 🤖 Segment 4: Live AI Copilot & Security (08:00 - 11:00)
- **Speaker Action**: Run a POST query on `/copilot/query` with text: `Compare Kohli vs Rohit` and show the output.
- **Narrative**:
  > "Now, let's look at the AI Copilot. It accepts natural language queries, pulls local document context using TF-IDF RAG, and automatically generates SQL SELECT statements. The generated SQL runs on the database and returns structured tables. To prevent security vulnerabilities, a middleware blocks prompt injection attempts and masks sensitive parameters like emails."

---

### ⚙️ Segment 5: DevOps, Monitoring, & Conclusion (11:00 - 15:00)
- **Speaker Action**: Show `docker-compose.yml`, Prometheus dashboard, and PDF download stream.
- **Narrative**:
  > "For production scaling, we have Terraform configuration files and Kubernetes deployments with Horizontal Pod Auto-scalers (HPA). The system is monitored via Prometheus scraping, showing live metrics in Grafana. To conclude, this platform provides a secure, production-ready environment for franchise analytics. Thank you, and I am open to questions."
