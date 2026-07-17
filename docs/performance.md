# Platform Performance Optimization

This document outlines the performance optimizations, compression, and caching systems.

---

## ⚡ Caching & Lazy Loading

### 1. Redis Caching Service
- API query responses (e.g. Dashboard KPIs, batting/bowling summaries) are cached in Redis with a 5-minute (300s) TTL.
- Cache keys use clear namespaces (e.g., `dashboard_kpis`).
- Bulk data imports (`POST /import/`) automatically execute `CacheService.clear()`, invalidating the cache immediately to prevent stale dashboard readings.

### 2. Gzip Compression
- Nginx is configured to compress text, CSS, JSON, and Javascript payloads using Gzip.
- Set `gzip_min_length 1000` to compress payloads larger than 1KB.

### 3. Database Connection Pooling
- Prevents database connection exhaustion by reusing connections from a shared pool managed by SQLAlchemy in `DatabaseHelper` (`src/utils/db_helper.py`).
