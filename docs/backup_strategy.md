# Disaster Recovery & Backup Strategy

This document details automated backups, restore strategies, and high availability (HA).

---

## 🗄️ Database Backup Schedules

The RDS PostgreSQL database is configured with automated backup rules to guarantee data retention:
- **Daily Snapshot**: Automated snapshots are taken daily with a **30-day retention period**.
- **Point-in-Time Recovery (PITR)**: Transaction logs (write-ahead logs) are archived to S3 every 5 minutes, allowing database restoration to any second within the retention window.

---

## 🏛️ High Availability & Failover

### 1. Database (RDS Multi-AZ)
- If the primary database instance encounters a hardware failure, RDS automatically promotes a standby replica in a different Availability Zone. The failover takes **60-120 seconds** with zero data loss, utilizing DNS propagation.

### 2. Cache (Redis Replication Group)
- Features a Multi-AZ replication group with automatic failover. If the primary master node goes offline, a read replica is promoted to master automatically.

### 3. Application Pods (Kubernetes)
- Backend pods run with `replicas: 2` across multiple nodes. The Kubernetes scheduler guarantees that if a node crashes, replicas are rescheduled immediately on other healthy nodes.
