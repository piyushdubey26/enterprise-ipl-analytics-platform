# Authentication & Authorization Manual

This manual details the security architecture, JWT token mechanics, and Role-Based Access Control (RBAC) implemented in `src/api/auth/jwt.py`.

---

## 🔑 JWT Token Framework

The API utilizes a dual-token JWT structure to balance security and usability:

1. **Access Token**:
   - **Type**: Bearer JWT.
   - **Expiration**: 30 minutes.
   - **Scope**: Contains the user ID, username, and role claim.
2. **Refresh Token**:
   - **Type**: Bearer JWT.
   - **Expiration**: 7 days.
   - **Scope**: Contains only user ID to issue new access tokens.

---

## 🛡️ Role-Based Access Control Matrix

The platform enforces permissions based on 4 functional user roles:

| API Namespace | Route Action | Read Only User | Team Manager | Analyst | Admin |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `/auth/` | Profile view | ✅ | ✅ | ✅ | ✅ |
| `/dashboard/` | View KPIs | ✅ | ✅ | ✅ | ✅ |
| `/players/` | View listings | ✅ | ✅ | ✅ | ✅ |
| `/export` | Run data export | ❌ | ❌ | ✅ | ✅ |
| `/import` | Bulk CSV import | ❌ | ✅ | ✅ | ✅ |
| `/notifications`| Send broadcasts | ❌ | ❌ | ✅ | ✅ |
| `/settings` | Update settings | ❌ | ❌ | ❌ | ✅ |

---

## 🔒 Hashing Implementation

Passwords are encrypted using **bcrypt** with a dynamically generated salt:
```python
# Hashing routine
salt = bcrypt.gensalt()
hashed = bcrypt.hashpw(password.encode("utf-8"), salt).decode("utf-8")
```
Check matching verification on login compares the raw input byte string directly with the database hash.
