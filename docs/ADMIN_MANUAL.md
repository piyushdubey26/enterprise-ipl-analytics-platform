# Admin & Maintenance Manual

This manual provides instructions for system administrators maintaining the **IPL Analytics Platform**.

---

## 🔐 Secrets Rotation

Rotate access credentials (JWT secret keys or database passwords) using the following steps:

### 1. Update Secrets
Update base64 parameters inside `k8s/secrets.yaml` or AWS Secrets Manager.

### 2. Redeploy Services
Trigger a rolling deployment update to apply changes to application pods:
```bash
kubectl rollout restart deployment/ipl-backend -n ipl-analytics
```

---

## 💾 Database Backups & Point-in-Time Restore (PITR)

### 1. Daily Backups
The RDS database instance is configured to create daily snapshots automatically.

### 2. PITR Restore Scenario
To restore the database state to a specific point in time:
1. Log in to the AWS RDS console.
2. Select the database instance `ipl-analytics-postgres`.
3. Click **Actions** > **Restore to Point in Time**.
4. Specify the target timestamp.
5. Launch the restored instance and update DNS Route53 target records.
