# Chattrix Setup & Execution Guide

## Prerequisites
- Node.js >= 18.0.0
- MySQL Server 8.0 (running on port 3306)
- Flutter SDK >= 3.13.0

---

## 1. Database Setup

1. Check `.env` in `backend/.env` with your MySQL credentials:
```ini
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=chattrix_db
```

2. Initialize MySQL database tables and seed:
```bash
cd backend
npm run db:init
```

---

## 2. Backend Server

Run in development mode:
```bash
cd backend
npm start
```
Server runs on: `http://localhost:5000`

---

## 3. Admin Web Portal (React + Tailwind)

```bash
cd admin
npm run dev
```
Open: `http://localhost:5173`
Default Superadmin login:
- **Email:** `admin@chattrix.com`
- **Password:** `Admin@123456`

---

## 4. Flutter Mobile Application

```bash
cd mobile
flutter run
```
