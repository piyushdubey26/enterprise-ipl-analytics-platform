# Export Manifest

This manifest documents all primary files and directories included in the **Enterprise IPL Analytics Platform** release package.

---

## 📂 Project Directory Structure

```
ipl-analytics-platform/
├── .github/
│   └── workflows/
│       └── ci.yml
├── database/
│   ├── schema.sql
│   ├── seed.sql
│   ├── procedures.sql
│   ├── indexes.sql
│   ├── functions.sql
│   ├── triggers.sql
│   ├── views.sql
│   ├── constraints.sql
│   └── analytics/ (15 category-specific SQL scripts)
├── src/
│   ├── analytics/ (vectorized cricket engines, visualizers, exporters)
│   ├── api/
│   │   ├── auth/ (JWT session tokens handlers)
│   │   ├── db/ (SQL session providers)
│   │   ├── services/ (cache & imports handlers)
│   │   ├── middleware/ (structured logging & error maps)
│   │   ├── copilot/ (AI LLM switcher, local RAG vector stores, prompts)
│   │   ├── schemas.py (Pydantic validation layers)
│   │   ├── routes.py (REST API endpoints controllers)
│   │   └── main.py (FastAPI application gateway)
│   ├── etl/ (extract, transform, load, quality checkers)
│   ├── machine_learning/ (scikit-learn & XGBoost model pipelines)
│   ├── prediction/ (outcome predictors and fantasy recommenders)
│   ├── config/ (settings configurations)
│   └── utils/ (date, validation, logging helpers)
├── tests/ (automated pytests suites covering DB, ETL, ML, Copilot, APIs)
├── k8s/ (namespace, StatefulSet, configmap, ingress deployments)
├── terraform/ (AWS networking, Multi-AZ RDS, ECS clusters provisioning)
├── monitoring/ (prometheus scrapers, custom Grafana dashboards)
├── docs/ (38 detailed analytical, architectural, and deployment manuals)
├── Dockerfile (optimized multi-stage FastAPI container builder)
├── Dockerfile.nginx & nginx.conf (reverse proxy container setup)
├── docker-compose.yml (multi-tier local development orchestration)
├── pyproject.toml & requirements.txt (dependencies specification)
├── VERSION.md (v1.0.0 semantic version token)
├── LICENSE (MIT Open Source License)
├── .gitignore (ignoring temporary files and virtualenv configurations)
└── README.md (project overview and quick start manual)
```
