# Developer Contribution Guide

This guide describes code standards, linting rules, and branch merging workflows.

---

## 🛠️ Local Sandbox & Testing Workflow

Follow this workflow to submit code contributions:

### 1. Create a Feature Branch
Create a branch named `feature/your-feature-name` from `main`.

### 2. Dependency Management
Install development packages using Poetry:
```bash
poetry install
```

### 3. Run Pytest Suite
Run the test suite to ensure all unit and integration tests pass before pushing:
```bash
poetry run pytest -v --cov=src
```

### 4. Continuous Integration Checks
Push the branch to GitHub to trigger the automated CI pipeline (`.github/workflows/ci.yml`). This compiles multi-stage Docker builds and runs verification tests.
