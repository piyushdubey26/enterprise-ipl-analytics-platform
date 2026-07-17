# Centralized Logging Architecture

This document describes the centralized logging framework, JSON structure, and audit trails.

---

## 🗂️ JSON Structured Logs

To facilitate ingestion by the ELK (Elasticsearch, Logstash, Kibana) stack or AWS CloudWatch, both Nginx and the Python backend produce logs in **Structured JSON** format:

### Nginx access log format:
```json
{
  "time_local": "18/Jul/2026:00:35:00 +0530",
  "remote_addr": "10.0.1.25",
  "request": "GET /api/v1/dashboard/kpis HTTP/1.1",
  "status": "200",
  "body_bytes_sent": "245",
  "request_time": "0.045",
  "http_referrer": "https://ipl-analytics.internal/",
  "http_user_agent": "Mozilla/5.0..."
}
```

---

## 🔐 Structured Audit Logs

- **Action Logging**: Any mutating HTTP requests (POST, PUT, DELETE) write a log starting with prefix `AUDIT_LOG:` containing the username.
- **Traceability**: Audit logs are routed to a high-retention log group (e.g. AWS CloudWatch log group retained for 365 days) for compliance reviews.
- **Exception Traces**: Uncaught exceptions are intercepted by `FastAPI Centralized Error Handler` and logged with trace logs and a unique `error_id`.
