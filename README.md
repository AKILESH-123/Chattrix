# Chattrix

**Chattrix** is a production-grade real-time communication platform featuring chat, voice and video calling.

## Architecture

1. **Flutter Mobile Application** (`mobile/`): Material 3, Riverpod, WebRTC voice/video, Socket.IO real-time chat.
2. **Node.js + Express Backend** (`backend/`): REST API, JWT auth, Multer file storage, MySQL2 connection pooling.
3. **MySQL 8.0 Database** (`database/`): Strict relational database schema with real foreign keys, cascades, indexes.
4. **React + Tailwind Admin Web App** (`admin/`): Live telemetry, user management, call analytics, moderation.

## Running Locally

Refer to [docs/SETUP.md](docs/SETUP.md) for full setup instructions.
