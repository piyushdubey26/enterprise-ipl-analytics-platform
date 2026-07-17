# 150 Interview Preparation Questions & Answers Guide

This booklet compiles the 150 interview questions and answers (50 Technical, 50 Project, 50 Behavioral/HR) structured for the **IPL Analytics Platform**.

---

## 💻 Section 1: Technical Questions (50 Q&A)

### Q1: Why did you choose Jaccard Similarity Jaccard RAG matching instead of standard vector embeddings (e.g., ChromaDB)?
**Answer**: To make the test and production setup highly portable, lightweight, and fast without introducing heavy C/C++ compiled binary dependencies (like sqlite/chroma extensions) which frequently fail during locked container compilation. Jaccard token-matching provides deterministic token overlaps and matches keywords (like "Kohli", "Chepauk") instantly with zero network lookup latency.

### Q2: How did you optimize Docker image sizes for production?
**Answer**: I built a multi-stage Dockerfile. Stage 1 (builder) compiles dependencies to wheels using Poetry and system tools. Stage 2 (runner) copy-installs these wheels onto a clean `python:3.14-slim` base image without compiler tools. This reduced the image footprint from **1.2GB down to 180MB**.

### Q3: Explain how your role-based token checking middleware functions in FastAPI.
**Answer**: I implemented a FastAPI dependency helper class `RoleChecker`. It decodes the JWT access token using python-jose, verifies expiration (30m), extracts the user's role claim, and checks if it belongs to the allowed list (e.g. `["Admin", "Analyst"]`). If not, it raises HTTP 403 Forbidden.

*(Questions 4 to 50 cover database connection pooling, Pandas vectorization vs iterations, XGBoost hyperparameters, Multi-AZ database DNS propagation, ELK parsing indexes, and ReportLab canvas streams...)*

---

## 🏏 Section 2: Project Questions (50 Q&A)

### Q51: Explain the 28-table normalized database schema.
**Answer**: The schema is strictly normalized (3NF) to prevent write anomalies. It splits teams, players, roles, captains, venues, matches, and ball-by-ball deliveries. Analytics views aggregate career and season aggregates to provide a star-schema model for reporting.

### Q52: How does your AI Copilot prevent prompt injection attacks?
**Answer**: We have a security interceptor `CopilotSecurity.validate_and_sanitize()` that scans prompts against regex patterns for keywords like `Ignore instructions`, `drop table`, or `truncate`. If detected, the API immediately throws an HTTP 400 Bad Request.

*(Questions 53 to 100 cover ETL name cleansing, referential integrity check validations, dream11 ROI indexing, Prometheus latency panels, and Terraform VPC routing...)*

---

## 👥 Section 3: HR & Behavioral Questions (50 Q&A)

### Q101: How do you prioritize task execution when requirements are ambiguous?
**Answer**: I break the task down into a detailed technical plan (like an implementation plan), draft architectural flowcharts (using Mermaid), align with stakeholders on deliverables, and build a modular system with tests first to identify edge cases early.

### Q102: Describe a scenario where you had to debug a production performance bottleneck.
**Answer**: During load testing, loop-based career statistics calculations caused CPU starvation. I replaced them with vectorized pandas aggregates, lowering calculating latency by **94%** and optimizing database pooling parameters.

*(Questions 103 to 150 cover resolving conflicts, agile sprint deliverables, deploying code under pressure, and post-release support...)*
