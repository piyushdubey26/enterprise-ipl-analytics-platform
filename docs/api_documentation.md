# REST API Reference Documentation

This document describes all endpoints in the **IPL Analytics Platform API (v1)**.

---

## 🔐 Authentication Endpoints

### 1. Register User
- **Endpoint**: `POST /api/v1/auth/register`
- **Request Body** (`UserRegisterSchema`):
  ```json
  {
    "username": "coach_alpha",
    "email": "alpha@csk.com",
    "password": "securepassword",
    "role": "Team Manager"
  }
  ```
- **Response** (`UserProfileSchema`): `201 Created`
- **Validation**: Username length \(\ge 3\), Password length \(\ge 6\), valid email format.

---

### 2. Login User
- **Endpoint**: `POST /api/v1/auth/login`
- **Request Body** (`UserLoginSchema`):
  ```json
  {
    "username": "coach_alpha",
    "password": "securepassword"
  }
  ```
- **Response** (`TokenResponseSchema`): `200 OK`
  ```json
  {
    "access_token": "eyJhbGciOi...",
    "refresh_token": "eyJhbGciOi...",
    "token_type": "bearer",
    "role": "Team Manager"
  }
  ```
- **Errors**: `401 Unauthorized` for invalid credentials.

---

## 📈 Dashboard & Analytics Endpoints

### 3. Get Dashboard KPIs
- **Endpoint**: `GET /api/v1/dashboard/kpis`
- **Security**: Public / Read Only access
- **Response**: `200 OK`
  ```json
  {
    "total_matches": 950,
    "total_runs": 284000,
    "total_wickets": 10500,
    "total_players": 650,
    "average_first_innings_score": 165.4,
    "average_second_innings_score": 152.1
  }
  ```

---

## 📥 Operations & Settings Endpoints

### 4. Bulk Data Import
- **Endpoint**: `POST /api/v1/import/{table_name}`
- **Security**: Requires JWT Access Token. Roles allowed: `Admin`, `Analyst`, `Team Manager`.
- **Request Type**: `multipart/form-data` containing a `file` field.
- **Response** (`ImportResponseSchema`): `201 Created`
  ```json
  {
    "imported_count": 12,
    "table": "matches",
    "status": "success"
  }
  ```
- **Errors**: `403 Forbidden` for wrong roles, `422 ValidationError` for file syntax, `500 DatabaseError` (rolls back transaction).

---

### 5. Update System Settings
- **Endpoint**: `PUT /api/v1/settings`
- **Security**: Requires JWT Access Token. Role allowed: `Admin`.
- **Request Body** (`SystemSettingsSchema`):
  ```json
  {
    "maintenance_mode": false,
    "enable_cache": true,
    "session_timeout_minutes": 45
  }
  ```
- **Response**: `200 OK`.
