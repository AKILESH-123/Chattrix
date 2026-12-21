const pool = require('../config/database');
const bcrypt = require('bcryptjs');

class UserController {
  // GET /api/v1/users/me
  static async getMe(req, res, next) {
    try {
      const userId = req.user.userId;
      const [rows] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.role, u.account_status, u.created_at, u.last_login_at,
                p.full_name, p.username, p.phone_number, p.profile_image, p.about, p.is_online, p.last_seen
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.id = ?`,
        [userId]
      );

      if (rows.length === 0) {
        return res.status(404).json({ success: false, message: 'User not found.' });
      }

      const user = rows[0];
      return res.status(200).json({
        success: true,
        data: {
          user: {
            id: user.id,
            uuid: user.uuid,
            email: user.email,
            role: user.role,
            accountStatus: user.account_status,
            fullName: user.full_name,
            username: user.username,
            phoneNumber: user.phone_number,
            profileImage: user.profile_image,
            about: user.about,
            isOnline: Boolean(user.is_online),
            lastSeen: user.last_seen,
            createdAt: user.created_at,
            lastLoginAt: user.last_login_at
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/users/me
  static async updateMe(req, res, next) {
    try {
      const userId = req.user.userId;
      const { fullName, username, phoneNumber, about, profileImage } = req.body;

      // If username change requested, verify uniqueness
      if (username) {
        const [existing] = await pool.query(
          'SELECT id FROM user_profiles WHERE username = ? AND user_id != ?',
          [username.trim().toLowerCase(), userId]
        );
        if (existing.length > 0) {
          return res.status(409).json({ success: false, message: 'Username is already in use.' });
        }
      }

      const updates = [];
      const values = [];

      if (fullName !== undefined) {
        updates.push('full_name = ?');
        values.push(fullName.trim());
      }
      if (username !== undefined) {
        updates.push('username = ?');
        values.push(username.trim().toLowerCase());
      }
      if (phoneNumber !== undefined) {
        updates.push('phone_number = ?');
        values.push(phoneNumber ? phoneNumber.trim() : null);
      }
      if (about !== undefined) {
        updates.push('about = ?');
        values.push(about.trim());
      }
      if (profileImage !== undefined) {
        updates.push('profile_image = ?');
        values.push(profileImage);
      }

      if (updates.length > 0) {
        values.push(userId);
        await pool.query(
          `UPDATE user_profiles SET ${updates.join(', ')} WHERE user_id = ?`,
          values
        );
      }

      return UserController.getMe(req, res, next);
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/users/me/avatar
  static async updateAvatar(req, res, next) {
    try {
      const userId = req.user.userId;
      if (!req.file) {
        return res.status(400).json({ success: false, message: 'No image file uploaded.' });
      }

      const avatarUrl = `/uploads/avatars/${req.file.filename}`;
      await pool.query(
        'UPDATE user_profiles SET profile_image = ? WHERE user_id = ?',
        [avatarUrl, userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Profile picture updated successfully.',
        data: { profileImage: avatarUrl }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/users/me/password
  static async changePassword(req, res, next) {
    try {
      const userId = req.user.userId;
      const { currentPassword, newPassword } = req.body;

      if (!currentPassword || !newPassword) {
        return res.status(400).json({
          success: false,
          message: 'Current password and new password are required.'
        });
      }

      if (newPassword.length < 6) {
        return res.status(400).json({
          success: false,
          message: 'New password must be at least 6 characters long.'
        });
      }

      const [rows] = await pool.query('SELECT password_hash AS password FROM users WHERE id = ?', [userId]);
      if (rows.length === 0) {
        return res.status(404).json({ success: false, message: 'User not found.' });
      }

      let isMatch = (rows[0].password === currentPassword);
      if (!isMatch && rows[0].password && rows[0].password.startsWith('$2')) {
        isMatch = await bcrypt.compare(currentPassword, rows[0].password);
      }
      if (!isMatch) {
        return res.status(400).json({ success: false, message: 'Incorrect current password.' });
      }

      await pool.query('UPDATE users SET password_hash = ? WHERE id = ?', [newPassword, userId]);

      // Revoke existing sessions
      await pool.query(
        'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ? AND revoked_at IS NULL',
        [userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Password changed successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/users/me/email
  static async changeEmail(req, res, next) {
    try {
      const userId = req.user.userId;
      const { newEmail, password } = req.body;

      if (!newEmail) {
        return res.status(400).json({ success: false, message: 'New email is required.' });
      }

      // Check existing email
      const [exists] = await pool.query('SELECT id FROM users WHERE email = ? AND id != ?', [newEmail.trim().toLowerCase(), userId]);
      if (exists.length > 0) {
        return res.status(409).json({ success: false, message: 'Email is already registered.' });
      }

      if (password) {
        const [rows] = await pool.query('SELECT password_hash AS password FROM users WHERE id = ?', [userId]);
        if (rows.length > 0) {
          let isMatch = (rows[0].password === password);
          if (!isMatch && rows[0].password && rows[0].password.startsWith('$2')) {
            isMatch = await bcrypt.compare(password, rows[0].password);
          }
          if (!isMatch) {
            return res.status(400).json({ success: false, message: 'Incorrect password.' });
          }
        }
      }

      await pool.query('UPDATE users SET email = ? WHERE id = ?', [newEmail.trim().toLowerCase(), userId]);

      return res.status(200).json({
        success: true,
        message: 'Email address updated successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/users/me
  static async deleteAccount(req, res, next) {
    try {
      const userId = req.user.userId;
      const { password } = req.body;

      if (password) {
        const [rows] = await pool.query('SELECT password_hash AS password FROM users WHERE id = ?', [userId]);
        if (rows.length > 0) {
          let isMatch = (rows[0].password === password);
          if (!isMatch && rows[0].password && rows[0].password.startsWith('$2')) {
            isMatch = await bcrypt.compare(password, rows[0].password);
          }
          if (!isMatch) {
            return res.status(400).json({ success: false, message: 'Incorrect password.' });
          }
        }
      }

      // Mark account as deleted
      await pool.query("UPDATE users SET account_status = 'DELETED' WHERE id = ?", [userId]);
      await pool.query('UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ?', [userId]);
      await pool.query('UPDATE user_profiles SET is_online = FALSE WHERE user_id = ?', [userId]);

      return res.status(200).json({
        success: true,
        message: 'Account deleted successfully.'
      });
    } catch (error) {
      next(error);
    }
  }


  // GET /api/v1/users/search?q=...
  static async searchUsers(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const query = req.query.q ? req.query.q.trim() : '';

      if (!query) {
        return res.status(200).json({ success: true, data: { users: [] } });
      }

      const searchPattern = `%${query}%`;
      const [users] = await pool.query(
        `SELECT u.id, u.uuid, u.email, p.full_name, p.username, p.profile_image, p.about, p.is_online, p.last_seen
         FROM users u
         JOIN user_profiles p ON u.id = p.user_id
         WHERE u.id != ? 
           AND u.account_status = 'ACTIVE'
           AND (p.full_name LIKE ? OR p.username LIKE ? OR u.email LIKE ?)
         LIMIT 20`,
        [currentUserId, searchPattern, searchPattern, searchPattern]
      );

      return res.status(200).json({
        success: true,
        data: { users }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/users/:id
  static async getUserById(req, res, next) {
    try {
      const targetId = req.params.id;
      const [rows] = await pool.query(
        `SELECT u.id, u.uuid, p.full_name, p.username, p.profile_image, p.about, p.is_online, p.last_seen
         FROM users u
         JOIN user_profiles p ON u.id = p.user_id
         WHERE u.id = ? AND u.account_status = 'ACTIVE'`,
        [targetId]
      );

      if (rows.length === 0) {
        return res.status(404).json({ success: false, message: 'User not found.' });
      }

      return res.status(200).json({
        success: true,
        data: { user: rows[0] }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/users/me/settings
  static async getUserSettings(req, res, next) {
    try {
      const userId = req.user.userId;
      const [rows] = await pool.query(
        'SELECT * FROM user_settings WHERE user_id = ?',
        [userId]
      );

      if (rows.length === 0) {
        // Create default settings row if not present
        await pool.query(
          'INSERT INTO user_settings (user_id) VALUES (?) ON DUPLICATE KEY UPDATE user_id = user_id',
          [userId]
        );
        const [newRows] = await pool.query(
          'SELECT * FROM user_settings WHERE user_id = ?',
          [userId]
        );
        return res.status(200).json({
          success: true,
          data: { settings: newRows[0] || {} }
        });
      }

      return res.status(200).json({
        success: true,
        data: { settings: rows[0] }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/users/me/settings
  static async updateUserSettings(req, res, next) {
    try {
      const userId = req.user.userId;
      const allowedFields = [
        'privacy_last_seen',
        'privacy_online_status',
        'privacy_profile_photo',
        'privacy_about',
        'read_receipts',
        'typing_indicators',
        'notifications_messages',
        'notifications_calls',
        'notifications_groups',
        'notification_sound',
        'notification_vibrate',
        'enter_is_send',
        'media_auto_download_wifi',
        'media_auto_download_cellular',
        'theme_mode',
        'language'
      ];

      const updates = [];
      const values = [];

      for (const field of allowedFields) {
        if (req.body[field] !== undefined) {
          updates.push(`${field} = ?`);
          values.push(req.body[field]);
        }
      }

      // Ensure row exists
      await pool.query(
        'INSERT IGNORE INTO user_settings (user_id) VALUES (?)',
        [userId]
      );

      if (updates.length > 0) {
        values.push(userId);
        await pool.query(
          `UPDATE user_settings SET ${updates.join(', ')} WHERE user_id = ?`,
          values
        );
      }

      const [rows] = await pool.query(
        'SELECT * FROM user_settings WHERE user_id = ?',
        [userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Settings updated successfully.',
        data: { settings: rows[0] }
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = UserController;

