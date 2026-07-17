# Backend Services & Gateway Architecture

This document describes the design, responsibilities, and data flows of the **IPL Analytics Platform** backend architecture.

---

## 🏗️ System Components Diagram

```mermaid
graph TD
    Client[Web / BI Client] -->|HTTP Request| Gateway[API Gateway / FastAPI Router]
    Gateway -->|Verify Token| AuthService[Authentication Service]
    Gateway -->|Fetch Query / Clear Cache| CacheService[Redis Caching Service]
    Gateway -->|Execute Metrics Query| AnalyticsService[Analytics Service]
    Gateway -->|Bulk upload CSV/Excel| ImportService[Data Import Service]
    
    AuthService -->|Read / Write Users| DB[(PostgreSQL Database)]
    AnalyticsService -->|Read Views / Procs| DB
    ImportService -->|Write Transactions| DB
```

---

## ⚙️ Service Catalog Responsibilities

### 1. API Gateway / Routing Service
- **Location**: `src/api/main.py`
- **Responsibility**: Single entry point for routing REST API calls, mapping paths, exposing Swagger UI, checking health, binding CORS policies, and executing structured logs middleware.

### 2. Authentication & Authorization Service
- **Location**: `src/api/auth/jwt.py`
- **Responsibility**: Password security hashing, JWT token creation, token expiration checking, refresh scopes, and role validation.

### 3. Analytics Service
- **Location**: `src/api/services/analytics.py`
- **Responsibility**: Maps structured data queries to database views (Orange/Purple Cap standings, venue difficulty index, captain ratings).

### 4. Data Import Service
- **Location**: `src/api/services/data_import.py`
- **Responsibility**: Decodes raw streams of CSV, JSON, and Excel documents. Enforces duplicate checking constraints, validates datatypes, and manages transactional rollbacks.

### 5. Caching Service
- **Location**: `src/api/services/cache.py`
- **Responsibility**: Throttles database workloads by caching high-frequency queries in Redis, automatically invalidating caches on upload modifications.
