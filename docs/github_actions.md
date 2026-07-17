# CI/CD Pipeline Automation

This manual details the GitHub Actions pipelines configuration in `.github/workflows/ci.yml`.

---

## 🎛️ Pipeline Job Workflow

The pipeline is triggered automatically on push or pull requests to the `main` branch:

### Job 1: Lint & Test (`lint-and-test`)
- Runs on a hosted `ubuntu-latest` worker.
- Sets up Python `3.14` and installs Poetry.
- Runs `poetry run pytest -v --cov=src` to verify code correctness and coverage.

### Job 2: Build & Push (`docker-build-and-push`)
- Executes only on successful test runs on the `main` branch.
- Sets up QEMU and Docker Buildx.
- Compiles the backend Docker image using GitHub Actions runner cache endpoints (`cache-from` and `cache-to` using gha drivers).
- Simulates an AWS ECS service rollout deployment:
  ```bash
  aws ecs update-service --cluster ipl-analytics-cluster --service ipl-backend-service --force-new-deployment
  ```
