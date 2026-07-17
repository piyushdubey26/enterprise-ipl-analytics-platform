# AI Copilot Capabilities & Service Manual

This manual describes the design and user capabilities of the **Enterprise AI Copilot** integrated into the **IPL Analytics Platform**.

---

## 🚀 Capabilities Overview

The AI Copilot operates as a decision intelligence assistant, bridging the gap between natural language questions and high-performance databases:

1. **Natural Language Questions**: Translates cricket queries (e.g. "Who has the highest strike rate in death overs?") into actionable data insights.
2. **Auto SQL Generation**: Generates PostgreSQL queries dynamically matching database table structures and schemas.
3. **Context-Driven Answers**: Leverages RAG context to supply citations and sources for quoted stats.
4. **Dashboard Chart Explainer**: Accepts charts data tables to construct narrative trend summaries and highlight anomalies.
5. **Voice Command Assistant**: Integrates mock audio parsing pipelines for voice-controlled navigation.

---

## 🔐 Prompt Injection & Sanitization Protection

To guarantee safe deployment against malicious inputs, the Copilot runs a security layer:
- **Injection Patterns Filtering**: Detects words like `Ignore instructions`, `DROP TABLE`, or `system override`.
- **Sensitive Data Masking**: Masks user email addresses, API tokens, and login passwords prior to transmitting prompts to LLM endpoints.
- **SQL Execution Sandbox**: Restricts auto-generated database execution strictly to `SELECT` statement schemas, blocking `UPDATE` or `DELETE` commands.
