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
app.set('io', io);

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
    const [convCols] = await pool.query(
      `SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'conversations' AND COLUMN_NAME IN ('disappearing_duration', 'theme_preference')`
    );
    const existingConvCols = convCols.map(c => c.COLUMN_NAME);
    if (!existingConvCols.includes('disappearing_duration')) {
      await pool.query("ALTER TABLE conversations ADD COLUMN disappearing_duration VARCHAR(20) NOT NULL DEFAULT 'off'");
      console.log('[DB Migration] Added disappearing_duration to conversations');
    }
    if (!existingConvCols.includes('theme_preference')) {
      await pool.query("ALTER TABLE conversations ADD COLUMN theme_preference VARCHAR(30) NOT NULL DEFAULT 'default'");
      console.log('[DB Migration] Added theme_preference to conversations');
    }
    const [cmCols] = await pool.query(
      `SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'conversation_members' AND COLUMN_NAME = 'muted_until'`
    );
    if (cmCols.length === 0) {
      await pool.query('ALTER TABLE conversation_members ADD COLUMN muted_until DATETIME NULL DEFAULT NULL');
      console.log('[DB Migration] Added muted_until to conversation_members');
    }
    const [callCols] = await pool.query(
      `SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'calls' AND COLUMN_NAME = 'end_reason'`
    );
    if (callCols.length === 0) {
      await pool.query('ALTER TABLE calls ADD COLUMN end_reason VARCHAR(50) NULL DEFAULT NULL');
      console.log('[DB Migration] Added end_reason to calls');
    }
    await pool.query(`
      CREATE TABLE IF NOT EXISTS app_releases (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        version_name VARCHAR(30) NOT NULL,
        build_number INT UNSIGNED NOT NULL,
        minimum_supported_version VARCHAR(30) NOT NULL DEFAULT '1.0.0',
        minimum_supported_build_number INT UNSIGNED NOT NULL DEFAULT 1,
        download_url VARCHAR(500) NOT NULL,
        release_notes JSON NULL,
        force_update BOOLEAN NOT NULL DEFAULT FALSE,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        release_date DATE NULL,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_ar_active (is_active, build_number)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    await pool.query(`
      CREATE TABLE IF NOT EXISTS user_restrictions (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        user_id INT UNSIGNED NOT NULL,
        admin_id INT UNSIGNED NOT NULL,
        restriction_type ENUM('SUSPENDED', 'BLOCKED') NOT NULL,
        reason TEXT NULL,
        expires_at DATETIME NULL DEFAULT NULL,
        is_active BOOLEAN NOT NULL DEFAULT TRUE,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_ur_user (user_id),
        INDEX idx_ur_active_exp (is_active, expires_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    await pool.query(`
      CREATE TABLE IF NOT EXISTS admin_audit_logs (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        admin_id INT UNSIGNED NOT NULL,
        action VARCHAR(80) NOT NULL,
        target_type VARCHAR(40) NOT NULL,
        target_id INT UNSIGNED NULL,
        reason TEXT NULL,
        metadata JSON NULL,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_audit_admin (admin_id),
        INDEX idx_audit_target (target_type, target_id),
        INDEX idx_audit_created (created_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    await pool.query(`
      CREATE TABLE IF NOT EXISTS contact_requests (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        sender_id INT UNSIGNED NOT NULL,
        receiver_id INT UNSIGNED NOT NULL,
        status ENUM('PENDING', 'ACCEPTED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uniq_sender_receiver (sender_id, receiver_id),
        INDEX idx_cr_sender (sender_id),
        INDEX idx_cr_receiver (receiver_id),
        INDEX idx_cr_status (status)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    await pool.query(`
      CREATE TABLE IF NOT EXISTS navbar_items (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        nav_key VARCHAR(60) NOT NULL,
        label VARCHAR(60) NOT NULL,
        icon VARCHAR(40) NOT NULL DEFAULT 'chat',
        destination VARCHAR(60) NOT NULL,
        is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
        display_order INT NOT NULL DEFAULT 0,
        is_system BOOLEAN NOT NULL DEFAULT FALSE,
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uniq_navbar_key (nav_key),
        INDEX idx_navbar_order (is_enabled, display_order)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    const [navCount] = await pool.query('SELECT COUNT(*) AS cnt FROM navbar_items');
    if (Number(navCount[0].cnt) === 0) {
      await pool.query(`
        INSERT INTO navbar_items (nav_key, label, icon, destination, is_enabled, display_order, is_system)
        VALUES
          ('chats', 'Chats', 'chat', 'chats', 1, 0, 1),
          ('calls', 'Calls', 'call', 'calls', 1, 1, 1),
          ('contacts', 'Contacts', 'contacts', 'contacts', 1, 2, 1),
          ('settings', 'Settings', 'settings', 'settings', 1, 3, 1)
      `);
      console.log('[DB Migration] Seeded default navbar_items (Chats, Calls, Contacts, Settings)');
    }
    await pool.query(`
      CREATE TABLE IF NOT EXISTS user_device_tokens (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        user_id INT UNSIGNED NOT NULL,
        fcm_token VARCHAR(512) NOT NULL,
        device_type VARCHAR(30) NOT NULL DEFAULT 'android',
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uniq_fcm_token (fcm_token),
        INDEX idx_udt_user (user_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    await pool.query(`
      CREATE TABLE IF NOT EXISTS user_notification_preferences (
        user_id INT UNSIGNED PRIMARY KEY,
        push_enabled BOOLEAN NOT NULL DEFAULT TRUE,
        message_notifications BOOLEAN NOT NULL DEFAULT TRUE,
        group_notifications BOOLEAN NOT NULL DEFAULT TRUE,
        audio_call_notifications BOOLEAN NOT NULL DEFAULT TRUE,
        video_call_notifications BOOLEAN NOT NULL DEFAULT TRUE,
        sound_enabled BOOLEAN NOT NULL DEFAULT TRUE,
        vibration_enabled BOOLEAN NOT NULL DEFAULT TRUE,
        show_message_preview BOOLEAN NOT NULL DEFAULT TRUE,
        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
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
