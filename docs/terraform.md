# Infrastructure as Code (IaC) with Terraform

This manual details the AWS production resources provisioned in `/terraform`.

---

## 🏗️ Resource Definitions

Executing `terraform apply` provisions a highly available production cloud environment:

### 1. VPC Networking
- **VPC CIDR**: `10.0.0.0/16`.
- **Public Subnets**: 2 subnets across US-East-1a and 1b (for NAT Gateways and ALB load balancers).
- **Private Subnets**: 2 subnets across US-East-1a and 1b (RDS databases, Elasticache instances, ECS workloads).

### 2. Multi-AZ Database RDS
- PostgreSQL engine version `16.1`.
- Multi-AZ replication enabled (highly available failover instance active in separate AZ).
- Class `db.t4g.micro` allocated with auto-scaling storage limit up to `100Gi`.

### 3. ElastiCache Redis
- Replication group with `2` cache node clusters.
- Automatic failover enabled.
- Node type `cache.t4g.micro` mapping port `6379`.
