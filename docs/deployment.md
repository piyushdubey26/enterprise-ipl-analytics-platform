# Enterprise Deployment Manual

This manual provides an overview of the deployment lifecycle for the **Enterprise IPL Analytics Platform**.

---

## 🗂️ Deployment Pipeline Overview

```mermaid
graph LR
    Dev[Developer Push] -->|Git Trigger| GHA[GitHub Actions]
    GHA -->|Lint & Test| Build[Docker Multi-Stage Build]
    Build -->|Push Image| ECR[AWS ECR]
    ECR -->|Deploy| ECS[AWS ECS Fargate]
```

---

## 🚀 Target Deployment Environments

1. **Local Development / QA**: Docker Compose (`docker-compose.yml`) local bridge network orchestration.
2. **Staging / Testing**: Single-node Kubernetes Namespace environment with cluster services.
3. **Production Cloud**: AWS ECS Fargate cluster with Multi-AZ Postgres RDS and ElastiCache Redis replication groups provisioned via Terraform IaC.
