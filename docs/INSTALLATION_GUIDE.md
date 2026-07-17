# Installation & Configuration Guide

This guide describes how to configure and launch the **IPL Analytics Platform**.

---

## 🛠️ Prerequisites

- **Python**: Version `3.14`
- **Poetry**: Version `1.8+`
- **Docker**: Engine version `20.10+`
- **Kubernetes**: (Optional) `kubectl` client matching cluster versions

---

## 🚀 Installation Workflows

### 1. Local Python Setup
1. Clone the repository and install dependencies:
   ```bash
   poetry install
   ```
2. Set up environment parameters:
   ```bash
   cp .env.example .env
   ```
3. Run the development server:
   ```bash
   poetry run uvicorn src.api.main:app --reload
   ```

### 2. Docker Compose Deployment
Build and start the container orchestration stack:
```bash
docker compose up -d --build
```

### 3. Kubernetes Deployment
Apply the manifests to the cluster:
```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/postgres.yaml
kubectl apply -f k8s/redis.yaml
kubectl apply -f k8s/backend.yaml
kubectl apply -f k8s/ingress.yaml
```
