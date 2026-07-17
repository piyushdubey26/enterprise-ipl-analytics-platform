# Local Docker Compose Orchestration

This document details the local multi-container composition.

---

## 🎛️ Composition Schema

The local development stack is run via `docker-compose.yml`:

```mermaid
graph TD
    Nginx[ipl_nginx:80] -->|Proxy /api/v1| Backend[ipl_backend:8000]
    Backend -->|Database| Postgres[ipl_postgres:5432]
    Backend -->|Cache| Redis[ipl_redis:6379]
```

---

## 🚀 Execution Instructions

### 1. Start composition in background:
```bash
docker compose up -d --build
```

### 2. Verify health statuses:
```bash
docker compose ps
```

### 3. Check logs:
```bash
docker compose logs -f backend
```
