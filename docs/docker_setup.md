# Docker Containerization Guide

This guide details the optimized multi-stage build configurations defined in `Dockerfile`.

---

## 🏗️ Multi-Stage Optimization

To minimize image footprints and eliminate compiler requirements from runtime servers, the container build runs in two distinct stages:

### Stage 1: Dependency Builder
- Uses a slim Python base: `python:3.14-slim`.
- Installs compilation tools: `build-essential`, `libpq-dev`.
- Exports Poetry dependencies via `poetry export` to a standard `requirements.txt`.
- Compiles local Python `.whl` files into a cache folder: `/app/wheels`.

### Stage 2: Runtime Container
- Inherits from clean `python:3.14-slim`.
- Copies `/app/wheels` from the builder stage and installs them with pip offline. This cuts build footprint from ~1.2GB down to **~180MB**.
- Sets non-privileged permissions: Runs under group `appgroup` and user `appuser`.
- Declares endpoint `HEALTHCHECK` leveraging curl.
