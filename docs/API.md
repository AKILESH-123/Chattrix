# Chattrix API Documentation

Base URL: `http://localhost:5000/api/v1`

All responses follow standard consistent formats:

**Success Response**:
```json
{
  "success": true,
  "message": "...",
  "data": {}
}
```

**Error Response**:
```json
{
  "success": false,
  "message": "...",
  "code": "..."
}
```

---

## Authentication (`/auth`)

### 1. Register User
`POST /api/v1/auth/register`
```json
{
  "email": "user@chattrix.com",
  "password": "Password123",
  "fullName": "Arun Kumar",
  "username": "arun",
  "phoneNumber": "+1234567890",
  "about": "Available"
}
```

### 2. User Login
`POST /api/v1/auth/login`
```json
{
  "email": "user@chattrix.com",
  "password": "Password123"
}
```

### 3. Refresh Token
`POST /api/v1/auth/refresh`
```json
{
  "refreshToken": "..."
}
```

---

## Real-Time Messaging (`/messages` & Socket.IO)

### Socket Events:
- `conversation:join` (convId)
- `conversation:leave` (convId)
- `message:send` -> emits `message:new`
- `typing:start`, `typing:stop`
- `user:online`, `user:offline`
- `call:initiate`, `call:answer`, `call:ice-candidate`, `call:end`

---

## Admin Endpoints (`/admin`)

- `POST /api/v1/admin/login` - Admin credential auth
- `GET /api/v1/admin/dashboard` - Live MySQL analytics and metrics
- `GET /api/v1/admin/users` - User list with pagination and search
- `PUT /api/v1/admin/users/:id/status` - Block / Suspend / Activate user
- `GET /api/v1/admin/calls` - WebRTC call logs and analytics
- `GET /api/v1/admin/reports` - Abuse reports review
- `GET /api/v1/admin/settings` - System settings management
