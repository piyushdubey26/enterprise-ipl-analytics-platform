# Interactive Chat State & Sanitization

This document describes conversation history tracking, response formatting, and chat endpoints in `src/api/routes.py`.

---

## 🪵 Chat History State Management

1. **State Tracking**: Conversational history lists are structured as roles payloads:
   ```json
   [
     {"role": "user", "content": "Who scored the most runs in IPL 2024?"},
     {"role": "assistant", "content": "Virat Kohli scored 741 runs [1]..."}
   ]
   ```
2. **Context Retention**: Preceding messages are appended to the next LLM prompt, ensuring the assistant maintains context over multi-turn discussions.

---

## 🏗️ SQL Execution Outputs

When the user asks questions seeking database details, the Copilot automatically generates a PostgreSQL query:
1. The SQL query is extracted and executed against the database.
2. The returned dataset is injected directly into the LLM context.
3. The LLM summarizes the retrieved data into a clean, reader-friendly markdown table.
4. Both the SQL query and the database output are returned in the API response payload, allowing client applications to render the raw table if needed:
   ```json
   {
     "answer": "Virat Kohli has scored the most runs...",
     "citations": ["[1] Source: Player Records Catalog"],
     "sql_query": "SELECT player_name, total_runs FROM ipl.vw_player_career...",
     "sql_dataset": [{"player_name": "Virat Kohli", "total_runs": 6200}]
   }
   ```
This architecture keeps the AI Copilot fully transparent, auditable, and accurate.
