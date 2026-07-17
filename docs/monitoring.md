# Prometheus & Grafana Monitoring Manual

This manual details the metrics collection and monitoring configurations.

---

## 📊 Prometheus Configuration

- **File**: `monitoring/prometheus.yml`
- **Scrape Interval**: Configured to scrape targets every **15 seconds**.
- **Scraping Targets**:
  - `prometheus`: Gathers self-metrics.
  - `ipl-backend-api`: Scrapes `/metrics` exposed by the FastAPI application.

---

## 🎛️ Grafana Metrics Dashboard

The custom dashboard JSON is stored at `monitoring/grafana_dashboard.json` and exposes two key panels:

### 1. FastAPI Request Rate (RPS)
Calculates current incoming HTTP request rate over a 5-minute sliding window:
```promql
sum(rate(http_requests_total[5m]))
```

### 2. API P99 Latency (seconds)
Identifies the 99th percentile of response latencies (helping catch outliers and latency anomalies):
```promql
histogram_quantile(0.99, sum(rate(http_request_duration_seconds_bucket[5m])) by (le))
```
