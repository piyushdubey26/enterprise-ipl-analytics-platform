# IPL ETL Pipeline Documentation

This document describes the design and orchestration of the Extract, Transform, Load (ETL) pipeline for the **IPL Analytics Platform**.

---

## 🔄 ETL Workflow Diagram

```mermaid
flowchart TD
    start([Start Pipeline]) --> detect{Detect local CSVs?}
    detect -- No --> download[Download from Github Mirrors]
    detect -- Yes --> extract[Load raw DataFrames]
    download --> extract
    
    extract --> dq_check[Run Quality Assurer checks]
    dq_check --> transform[Apply Normalizations & Standardizations]
    transform --> validate[Enforce pre-load schemas & validations]
    
    validate --> cache_lookups[Query and Cache database entity IDs]
    cache_lookups --> filter_existing[Filter existing Match IDs]
    filter_existing --> load_matches[Insert new matches]
    load_matches --> load_deliveries[Bulk COPY deliveries]
    
    load_deliveries --> stats_refresh[Invoke Stored Procedures for stats refresh]
    stats_refresh --> stop([Finish Pipeline])
```

---

## 🛠️ ETL Component Index

### 1. Extractor (`src/etl/extract.py`)
- **Auto-Detection**: Scans `data/raw` for matches and deliveries files.
- **Remote Mirroring**: If files are missing, it uses a standard urllib request with custom user-agents to fetch mirrors of historical IPL ball-by-ball matches datasets from public GitHub repositories.

### 2. Transformer (`src/etl/transform.py`)
- **Team Standardizer**: Normalizes variations in franchise names (e.g. mapping defunct names or abbreviations like "KXP" -> "Punjab Kings").
- **Venue Cleaner**: Matches similar venue labels to prevent duplicates (e.g. Standardizes "M Chinnaswamy Stadium" to "M. Chinnaswamy Stadium").
- **Player & Umpire Normalizer**: Standardizes whitespace.
- **Score Correction**: Ensures total runs equal batsman runs plus extras.

### 3. Validator (`src/etl/validate.py`)
- **Schema & Type check**: Enforces structural matching and integer/date data types.
- **Referential Integrity**: Guarantees all delivery logs match a valid fixture ID.

### 4. Data Quality Assurer (`src/etl/quality.py`)
- **Anomaly Detection**: Flags logical errors:
  - Match win margin < 0 or win margin > 200 runs.
  - Delivery runs scored off a single ball > 10 runs.
  - Overs outside standard 0-19 range.
- **Coverage Profiling**: Generates percentage-missing values metrics per column.

### 5. Loader (`src/etl/load.py`)
- **Local Cache Resolutions**: Resolves primary/foreign key mappings (countries, cities, venues, players, teams) in-memory before loading match files.
- **Fast Copy Protocols**: Utilizes raw PostgreSQL connection streams via `copy_expert` to bulk copy delivery records, providing up to 50x speedup compared to standard inserts.
- **Incremental Loading**: Scans existing match IDs in target database to skip duplicate fixtures on subsequent runs.
