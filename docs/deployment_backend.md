# Production Backend Deployment Guide

This guide details the procedures for deploying the FastAPI backend to a production environment.

---

## 🚀 WSGI/ASGI Production Server Configuration

In production, run the FastAPI application behind **Uvicorn** workers managed by **Gunicorn**:

```bash
# Start Gunicorn server with Uvicorn workers
gunicorn src.api.main:app \
    --workers 4 \
    --worker-class uvicorn.workers.UvicornWorker \
    --bind 0.0.0.0:8000 \
    --access-logformat '%(h)s %(l)s %(u)s %(t)s "%(r)s" %(s)s %(b)s "%(f)s" "%(a)s"' \
    --log-level info
```

### Worker Count Formula
The optimal number of workers to prevent process starvation:
\[Workers = (2 \times \text{CPU Cores}) + 1\]

---

## 🐳 Docker Deployment Setup

The backend service is configured as part of the multi-stage Docker build:

```yaml
# docker-compose.yml extract
services:
  backend:
    build:
      context: .
      dockerfile: Dockerfile
    command: uvicorn src.api.main:app --host 0.0.0.0 --port 8000
    ports:
      - "8000:8000"
    environment:
      - ENV=production
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_NAME=ipl_analytics
    depends_on:
      - postgres
```

---

## 🪵 Log Management & Audit Monitoring

1. **Access Logs**: Written in structured JSON format to stdout/stderr. Ensure log forwarders (FluentBit, Logstash) forward them directly to central aggregators.
2. **Audit Tracking**: Structured logs starting with `AUDIT_LOG:` capture security operations (data imports, settings modifications). Send these to dedicated security alerts queues.
