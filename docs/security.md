# Platform Security Architecture

This document describes the platform security protocols, API protections, and firewall recommendations.

---

## 🔒 End-to-End Protections

### 1. Ingress & API Gateway Protection
- External traffic is terminated via HTTPS using TLS 1.3 certificates.
- Nginx proxy blocks non-standard HTTP verbs and imposes connection limits (`limit-connections: 5`) and request rate-limiting (`limit-rps: 10`) to mitigate DDoS attempts.

### 2. Prompt Injection Interceptor
- Input validation scans all NLP prompts for SQL injection keywords (e.g. `DROP TABLE`, `TRUNCATE`, `ALTER`) and instruction-bypass keywords (e.g. `Ignore instructions`). Matches are blocked with HTTP 400 Bad Request.

### 3. Role-Based Access Control (RBAC)
- Token-based security validates user roles (`Admin`, `Analyst`, `Team Manager`, `Read Only User`) prior to endpoint access.
- Cryptographic keys (`SECRET_KEY`) are base64 encoded and stored in Kubernetes `Secret` namespaces or AWS Secrets Manager.
