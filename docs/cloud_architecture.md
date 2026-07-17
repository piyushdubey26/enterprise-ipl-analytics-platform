# Production Cloud Architecture

This document describes the multi-tier production architecture designed for AWS, Azure, and Google Cloud Platform (GCP).

---

## 🏛️ Multi-Tier Architecture Layout

```
                        [ Internet User ]
                                | (HTTPS:443)
                         [ DNS Route53 ]
                                |
                    [ Application Load Balancer ]
                       /                 \
            [ Public Subnet A ]    [ Public Subnet B ]
            (NAT Gateway A)        (NAT Gateway B)
                  |                      |
            [ Private Subnet A ]   [ Private Subnet B ]
            (FastAPI ECS Task A)   (FastAPI ECS Task B)
                  \                      /
             [ RDS Postgres Multi-AZ ] <--- [ ElastiCache Redis ]
```

---

## ☁️ Cross-Cloud Resource Mapping

The platform resources map across clouds as follows:

| Component | AWS Resource | Azure Resource | GCP Resource |
| :--- | :--- | :--- | :--- |
| **Networking** | VPC | Virtual Network (VNet) | VPC Network |
| **Load Balancer** | ALB (Application Load Balancer) | Azure Application Gateway | Cloud Load Balancing |
| **Workloads** | ECS Fargate / EKS | Azure Container Apps / AKS | Cloud Run / GKE |
| **Database** | RDS Multi-AZ PostgreSQL | Azure Database for PostgreSQL | Cloud SQL for PostgreSQL |
| **Caching** | ElastiCache Redis | Azure Cache for Redis | Memorystore for Redis |
| **Secrets** | Secrets Manager | Azure Key Vault | Secret Manager |
