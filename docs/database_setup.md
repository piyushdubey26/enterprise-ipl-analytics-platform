# Database Connection & Setup Guide

This document describes how to configure the PostgreSQL database connection pool, initialize tables, and optimize queries.

---

## 🔌 Connection Pool Configuration

The API database layer uses **SQLAlchemy** to connect to PostgreSQL with a resilient connection pool:

```python
# Location: src/utils/db_helper.py
engine = create_engine(
    db_url,
    pool_pre_ping=True,      # Checks connection health before executing query
    pool_size=10,            # Permanent pool size
    max_overflow=20,         # Maximum temporary connections above pool_size
    pool_recycle=3600        # Recycles connections every hour
)
```

---

## 🛠️ Table Initialization Setup

To set up the database structure, run the DDL schema file:

```bash
# Connect to PostgreSQL container and execute the schema DDL
docker exec -i ipl_postgres psql -U postgres -d ipl_analytics < database/schema.sql
```

This initializes the `ipl` schema along with all tables, constraints, foreign keys, and indexes.

---

## ⚡ Performance Optimization Guidelines

### 1. Repository Transaction Management
Always use scoped repository methods to perform queries. Wrap multi-table write operations in a transaction context:
```python
# Database operations are transactional
with DatabaseHelper.connection_scope() as conn:
    # SQL operations execute as a single block
    conn.execute(...)
    conn.execute(...)
    # Auto-committed on success, auto-rolled back on exception
```

### 2. Analytical Query Indexing
Ensure critical indexes are applied to analytical views:
- **Foreign Keys**: Index all column relationships (e.g. `match_id` in deliveries).
- **Date Columns**: Add DESC index sorting on `match_date` to boost dashboard logs queries.
