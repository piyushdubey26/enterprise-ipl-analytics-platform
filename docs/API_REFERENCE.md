# API Reference Document

This document lists the REST API endpoints and response payloads.

---

## 🔐 Authentication Endpoints

### 1. Register User
- **Endpoint**: `POST /api/v1/auth/register`
- **Request Body**:
  ```json
  {
    "username": "new_user",
    "email": "user@ipl.com",
    "password": "secretpassword",
    "role": "Analyst"
  }
  ```
- **Response**: `201 Created`

### 2. Login User
- **Endpoint**: `POST /api/v1/auth/login`
- **Request Body**:
  ```json
  {
    "username": "new_user",
    "password": "secretpassword"
  }
  ```
- **Response**:
  ```json
  {
    "access_token": "eyJhbG...",
    "refresh_token": "eyJhbG...",
    "role": "Analyst"
  }
  ```

---

## 🤖 AI Copilot Endpoints

### 3. Natural Language Query
- **Endpoint**: `POST /api/v1/copilot/query`
- **Request Body**:
  ```json
  {
    "query": "Compare Kohli vs Rohit",
    "history": []
  }
  ```
- **Response**:
  ```json
  {
    "answer": "Virat Kohli offers high anchoring stability...",
    "citations": ["[1] Source: Player Records Catalog"],
    "sql_query": "SELECT player_name, total_runs FROM ipl.vw_player_career...",
    "sql_dataset": [{"player_name": "Virat Kohli", "total_runs": 6200}]
  }
  ```
