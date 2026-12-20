const http = require('http');
const { Server } = require('socket.io');
const app = require('./app');
const initSocketHandlers = require('./sockets');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../.env') });

const PORT = process.env.PORT || 5000;
const HOST = '0.0.0.0';

const server = http.createServer(app);

// Initialize Socket.IO
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    credentials: false
  },
  pingTimeout: 30000,
  pingInterval: 25000
});

initSocketHandlers(io);

server.listen(PORT, HOST, () => {
  console.log(`====================================================`);
  console.log(`🚀 CHATTRIX SERVER RUNNING ON http://${HOST}:${PORT}`);
  console.log(`📡 Socket.IO Real-Time Engine Initialized`);
  console.log(`⚙️ Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`====================================================`);
});

// Periodic cleanup and socket notification for expired disappearing messages
const pool = require('./config/database');

async function ensureExpiresAtColumn() {
  try {
    const [cols] = await pool.query(
      `SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'messages' AND COLUMN_NAME = 'expires_at'`
    );
    if (cols.length === 0) {
      await pool.query(
        'ALTER TABLE messages ADD COLUMN expires_at DATETIME NULL DEFAULT NULL, ADD INDEX idx_messages_expires_at (expires_at)'
      );
      console.log('[DB Migration] Added missing expires_at column to messages table');
    }
  } catch (err) {
    console.error('[DB Migration Error]', err.message);
  }
}
ensureExpiresAtColumn();

setInterval(async () => {
  try {
    const [expired] = await pool.query(
      'SELECT id, conversation_id FROM messages WHERE expires_at IS NOT NULL AND expires_at <= NOW() AND is_deleted = 0'
    );
    if (expired.length > 0) {
      const expiredIds = expired.map(m => m.id);
      await pool.query(
        'UPDATE messages SET is_deleted = 1, deleted_for_all = 1 WHERE id IN (?)',
        [expiredIds]
      );
      // Group by conversation and notify clients
      for (const item of expired) {
        io.to(`conv_${item.conversation_id}`).emit('message:delete', {
          messageId: item.id,
          conversationId: item.conversation_id,
          deletedForAll: true,
          reason: 'expired'
        });
      }
    }
  } catch (err) {
    console.error('[Expired Message Cleanup Error]', err.message);
  }
}, 30000); // Check every 30 seconds

process.on('uncaughtException', (err) => {
  console.error('[UNCAUGHT EXCEPTION]', err);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('[UNHANDLED REJECTION]', reason);
});

module.exports = { server, io };
