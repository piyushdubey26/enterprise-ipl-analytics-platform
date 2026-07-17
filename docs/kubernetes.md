# Kubernetes Cluster Deployments

This manual details the cluster resources and manifests defined in `/k8s`.

---

## 🏛️ Resource Architecture

All services deploy into the dedicated namespace `ipl-analytics` to prevent cross-app interference:

### 1. StatefulSet (Postgres)
- **Postgres** deployment uses a `StatefulSet` with stable network identity.
- Attaches to a PersistentVolumeClaim (`postgres-pvc`) claiming `10Gi` storage.

### 2. Deployment (FastAPI Backend)
- Runs 2 replicas by default.
- Uses `HorizontalPodAutoscaler` (HPA) to scale dynamically (from 2 up to 10 pods) based on average CPU target utilization of **75%**.
- Includes `readinessProbe` and `livenessProbe` checking endpoints path `/docs`.
- Implements `RollingUpdate` rollout strategy (0 unavailable during deploy).

### 3. Ingress Routing
- Proxies HTTPS requests to `ipl-backend-service` utilizing Nginx ingress.
- Enforces annotations: `limit-rps: "10"` (rate limit rate of 10 requests per second) to mitigate brute-force denial attacks.
