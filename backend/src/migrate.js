const pool = require('./config/database');

async function run() {
  try {
    // 1. conversation_members mute
    try {
      await pool.query("ALTER TABLE conversation_members ADD COLUMN muted_until DATETIME NULL AFTER is_muted");
      console.log('Added muted_until to conversation_members');
    } catch (e) {
      console.log('conversation_members.muted_until note:', e.message);
    }

    // 2. conversations disappearing_messages_duration and per-conversation theme
    try {
      await pool.query("ALTER TABLE conversations ADD COLUMN disappearing_duration VARCHAR(20) DEFAULT 'off' AFTER group_image");
      console.log('Added disappearing_duration to conversations');
    } catch (e) {
      console.log('conversations.disappearing_duration note:', e.message);
    }

    try {
      await pool.query("ALTER TABLE conversations ADD COLUMN theme_preference VARCHAR(50) DEFAULT 'default' AFTER disappearing_duration");
      console.log('Added theme_preference to conversations');
    } catch (e) {
      console.log('conversations.theme_preference note:', e.message);
    }

    // 3. messages expires_at
    try {
      await pool.query("ALTER TABLE messages ADD COLUMN expires_at DATETIME NULL AFTER read_at");
      console.log('Added expires_at to messages');
    } catch (e) {
      console.log('messages.expires_at note:', e.message);
    }

    // 4. calls and call_participants schema enhancements
    try {
      await pool.query("ALTER TABLE calls MODIFY COLUMN status ENUM('CALLING','RINGING','ACCEPTED','CONNECTED','ENDED','MISSED','REJECTED','BUSY','CANCELLED','FAILED','TIMEOUT') NOT NULL DEFAULT 'CALLING'");
      console.log('Updated calls.status enum');
    } catch (e) {
      console.log('calls.status note:', e.message);
    }

    try {
      await pool.query("ALTER TABLE calls ADD COLUMN end_reason VARCHAR(50) NULL AFTER duration");
      console.log('Added end_reason to calls');
    } catch (e) {
      console.log('calls.end_reason note:', e.message);
    }

    try {
      await pool.query("ALTER TABLE call_participants MODIFY COLUMN status ENUM('INVITED','RINGING','ACCEPTED','DECLINED','LEFT','MISSED','BUSY','CANCELLED','TIMEOUT') NOT NULL DEFAULT 'INVITED'");
      console.log('Updated call_participants.status enum');
    } catch (e) {
      console.log('call_participants.status note:', e.message);
    }

    // 5. password_reset_tokens table and password_hash security
    try {
      await pool.query(`
        CREATE TABLE IF NOT EXISTS password_reset_tokens (
          id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
          user_id INT UNSIGNED NOT NULL,
          token_hash VARCHAR(255) NOT NULL,
          expires_at DATETIME NOT NULL,
          used_at DATETIME NULL,
          created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
          INDEX idx_user_id (user_id),
          INDEX idx_token_hash (token_hash),
          CONSTRAINT fk_prt_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
      `);
      console.log('Verified/Created password_reset_tokens table');
    } catch (e) {
      console.log('password_reset_tokens note:', e.message);
    }

    console.log('Database migrations completed successfully!');
  } catch (err) {
    console.error('Migration error:', err);
  } finally {
    await pool.end();
  }
}

run();
