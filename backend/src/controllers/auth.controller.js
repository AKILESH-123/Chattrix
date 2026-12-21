const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const pool = require('../config/database');
const { generateAccessToken, generateRefreshToken } = require('../utils/jwt');
const { ACCOUNT_STATUS, USER_ROLES } = require('../config/constants');

class AuthController {
  // POST /api/v1/auth/register
  static async register(req, res, next) {
    const connection = await pool.getConnection();
    try {
      const { email, password, fullName, username, phoneNumber, about } = req.body;

      if (!email || !password || !fullName || !username) {
        return res.status(400).json({
          success: false,
          message: 'Missing required fields: email, password, fullName, and username are required.'
        });
      }

      if (password.length < 6) {
        return res.status(400).json({
          success: false,
          message: 'Password must be at least 6 characters long.'
        });
      }

      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(email)) {
        return res.status(400).json({
          success: false,
          message: 'Please provide a valid email address.'
        });
      }

      await connection.beginTransaction();

      // Check unique email & username
      const [existingUsers] = await connection.query(
        'SELECT id, email FROM users WHERE email = ?',
        [email.toLowerCase().trim()]
      );
      if (existingUsers.length > 0) {
        await connection.rollback();
        return res.status(409).json({
          success: false,
          message: 'Email address is already registered.'
        });
      }

      const [existingUsernames] = await connection.query(
        'SELECT id FROM user_profiles WHERE username = ?',
        [username.trim().toLowerCase()]
      );
      if (existingUsernames.length > 0) {
        await connection.rollback();
        return res.status(409).json({
          success: false,
          message: 'Username is already taken. Please choose another.'
        });
      }

      const userUuid = uuidv4();

      // Insert User with plain text password as requested
      const [userResult] = await connection.query(
        `INSERT INTO users (uuid, email, password_hash, role, account_status, is_email_verified, last_login_at)
         VALUES (?, ?, ?, ?, ?, ?, NOW())`,
        [userUuid, email.toLowerCase().trim(), password, USER_ROLES.USER, ACCOUNT_STATUS.ACTIVE, true]
      );

      const userId = userResult.insertId;

      // Insert Profile
      await connection.query(
        `INSERT INTO user_profiles (user_id, full_name, username, phone_number, about, is_online, last_seen)
         VALUES (?, ?, ?, ?, ?, ?, NOW())`,
        [userId, fullName.trim(), username.trim().toLowerCase(), phoneNumber || null, about || 'Hey there! I am using Chattrix.', true]
      );

      // Generate Tokens
      const tokenPayload = { userId, uuid: userUuid, email: email.toLowerCase().trim(), role: USER_ROLES.USER };
      const accessToken = generateAccessToken(tokenPayload);
      const refreshToken = generateRefreshToken(tokenPayload);

      // Create Session
      const refreshTokenHash = await bcrypt.hash(refreshToken, 8);
      const userAgent = req.headers['user-agent'] || 'Unknown';
      const ipAddress = req.ip || req.connection.remoteAddress || '127.0.0.1';
      const deviceName = req.body.deviceName || 'Mobile Device';
      const deviceType = req.body.deviceType || 'Flutter Mobile';

      const expiresAt = new Date();
      expiresAt.setDate(expiresAt.getDate() + 30);

      await connection.query(
        `INSERT INTO user_sessions (user_id, refresh_token_hash, device_name, device_type, ip_address, user_agent, expires_at)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [userId, refreshTokenHash, deviceName, deviceType, ipAddress, userAgent, expiresAt]
      );

      await connection.commit();

      return res.status(201).json({
        success: true,
        message: 'Account registered successfully.',
        data: {
          user: {
            id: userId,
            uuid: userUuid,
            email: email.toLowerCase().trim(),
            role: USER_ROLES.USER,
            fullName: fullName.trim(),
            username: username.trim().toLowerCase(),
            phoneNumber: phoneNumber || null,
            profileImage: null,
            about: about || 'Hey there! I am using Chattrix.',
            isOnline: true
          },
          tokens: {
            accessToken,
            refreshToken
          }
        }
      });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }

  // POST /api/v1/auth/login
  static async login(req, res, next) {
    try {
      const { email, password, deviceName, deviceType } = req.body;

      if (!email || !password) {
        return res.status(400).json({
          success: false,
          message: 'Email and password are required.'
        });
      }

      const [rows] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.password_hash AS password, u.role, u.account_status,
                p.full_name, p.username, p.phone_number, p.profile_image, p.about, p.is_online
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.email = ?`,
        [email.toLowerCase().trim()]
      );

      if (rows.length === 0) {
        return res.status(401).json({
          success: false,
          message: 'Invalid email or password.'
        });
      }

      const user = rows[0];

      if (user.account_status !== ACCOUNT_STATUS.ACTIVE) {
        return res.status(403).json({
          success: false,
          message: `Account is ${user.account_status.toLowerCase()}. Please contact support.`
        });
      }

      // Check plain text password or fallback to bcrypt comparison for backward compatibility
      let isPasswordValid = (user.password === password);
      if (!isPasswordValid && user.password && user.password.startsWith('$2')) {
        isPasswordValid = await bcrypt.compare(password, user.password);
      }
      if (!isPasswordValid) {
        return res.status(401).json({
          success: false,
          message: 'Invalid email or password.'
        });
      }

      // Update last login
      await pool.query('UPDATE users SET last_login_at = NOW() WHERE id = ?', [user.id]);

      const tokenPayload = { userId: user.id, uuid: user.uuid, email: user.email, role: user.role };
      const accessToken = generateAccessToken(tokenPayload);
      const refreshToken = generateRefreshToken(tokenPayload);

      // Session registration
      const refreshTokenHash = await bcrypt.hash(refreshToken, 8);
      const userAgent = req.headers['user-agent'] || 'Unknown';
      const ipAddress = req.ip || req.connection.remoteAddress || '127.0.0.1';
      const expiresAt = new Date();
      expiresAt.setDate(expiresAt.getDate() + 30);

      await pool.query(
        `INSERT INTO user_sessions (user_id, refresh_token_hash, device_name, device_type, ip_address, user_agent, expires_at)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [user.id, refreshTokenHash, deviceName || 'Mobile Client', deviceType || 'Flutter App', ipAddress, userAgent, expiresAt]
      );

      return res.status(200).json({
        success: true,
        message: 'Logged in successfully.',
        data: {
          user: {
            id: user.id,
            uuid: user.uuid,
            email: user.email,
            role: user.role,
            fullName: user.full_name,
            username: user.username,
            phoneNumber: user.phone_number,
            profileImage: user.profile_image,
            about: user.about,
            isOnline: Boolean(user.is_online)
          },
          tokens: {
            accessToken,
            refreshToken
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/auth/google
  static async googleLogin(req, res, next) {
    const connection = await pool.getConnection();
    try {
      const { email, fullName, photoUrl, deviceName, deviceType } = req.body;

      if (!email) {
        return res.status(400).json({
          success: false,
          message: 'Email is required for Google Sign-In.'
        });
      }

      const normalizedEmail = email.toLowerCase().trim();

      // Check if user already exists
      const [existingUsers] = await connection.query(
        `SELECT u.id, u.uuid, u.email, u.role, u.account_status,
                p.full_name, p.username, p.phone_number, p.profile_image, p.about, p.is_online
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.email = ?`,
        [normalizedEmail]
      );

      let userId;
      let userUuid;
      let userObj;

      if (existingUsers.length > 0) {
        const existingUser = existingUsers[0];
        if (existingUser.account_status !== ACCOUNT_STATUS.ACTIVE) {
          return res.status(403).json({
            success: false,
            message: `Account is ${existingUser.account_status.toLowerCase()}. Please contact support.`
          });
        }

        userId = existingUser.id;
        userUuid = existingUser.uuid;

        // Optionally update profile image or online status
        await connection.query('UPDATE users SET last_login_at = NOW() WHERE id = ?', [userId]);

        userObj = {
          id: userId,
          uuid: userUuid,
          email: existingUser.email,
          role: existingUser.role,
          fullName: existingUser.full_name || fullName || 'Chattrix User',
          username: existingUser.username,
          phoneNumber: existingUser.phone_number,
          profileImage: existingUser.profile_image || photoUrl || null,
          about: existingUser.about,
          isOnline: true
        };
      } else {
        // Create new user account via Google
        await connection.beginTransaction();

        userUuid = uuidv4();
        // Set a random dummy password for oauth account
        const dummyPassword = uuidv4();

        const [userResult] = await connection.query(
          `INSERT INTO users (uuid, email, password_hash, role, account_status, is_email_verified, last_login_at)
           VALUES (?, ?, ?, ?, ?, ?, NOW())`,
          [userUuid, normalizedEmail, dummyPassword, USER_ROLES.USER, ACCOUNT_STATUS.ACTIVE, true]
        );

        userId = userResult.insertId;

        // Generate a unique username based on email or name
        let baseUsername = (normalizedEmail.split('@')[0] || 'user')
          .replace(/[^a-zA-Z0-9_]/g, '')
          .toLowerCase();
        if (baseUsername.length < 3) baseUsername = 'user_' + baseUsername;
        let finalUsername = baseUsername;
        let counter = 1;

        while (true) {
          const [checkUsernames] = await connection.query(
            'SELECT id FROM user_profiles WHERE username = ?',
            [finalUsername]
          );
          if (checkUsernames.length === 0) break;
          finalUsername = `${baseUsername}${counter}`;
          counter++;
        }

        const displayName = (fullName && fullName.trim().length > 0) ? fullName.trim() : finalUsername;

        await connection.query(
          `INSERT INTO user_profiles (user_id, full_name, username, profile_image, about, is_online, last_seen)
           VALUES (?, ?, ?, ?, ?, ?, NOW())`,
          [userId, displayName, finalUsername, photoUrl || null, 'Hey there! I am using Chattrix.', true]
        );

        await connection.commit();

        userObj = {
          id: userId,
          uuid: userUuid,
          email: normalizedEmail,
          role: USER_ROLES.USER,
          fullName: displayName,
          username: finalUsername,
          phoneNumber: null,
          profileImage: photoUrl || null,
          about: 'Hey there! I am using Chattrix.',
          isOnline: true
        };
      }

      // Generate JWT Tokens
      const tokenPayload = { userId, uuid: userUuid, email: normalizedEmail, role: userObj.role };
      const accessToken = generateAccessToken(tokenPayload);
      const refreshToken = generateRefreshToken(tokenPayload);

      // Session registration
      const refreshTokenHash = await bcrypt.hash(refreshToken, 8);
      const userAgent = req.headers['user-agent'] || 'Unknown';
      const ipAddress = req.ip || req.connection.remoteAddress || '127.0.0.1';
      const expiresAt = new Date();
      expiresAt.setDate(expiresAt.getDate() + 30);

      await pool.query(
        `INSERT INTO user_sessions (user_id, refresh_token_hash, device_name, device_type, ip_address, user_agent, expires_at)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [userId, refreshTokenHash, deviceName || 'Mobile Client (Google)', deviceType || 'Flutter App', ipAddress, userAgent, expiresAt]
      );

      return res.status(200).json({
        success: true,
        message: 'Logged in with Google successfully.',
        data: {
          user: userObj,
          tokens: {
            accessToken,
            refreshToken
          }
        }
      });
    } catch (error) {
      if (connection) {
        try { await connection.rollback(); } catch (_) {}
      }
      next(error);
    } finally {
      if (connection) connection.release();
    }
  }

  // POST /api/v1/auth/refresh
  static async refresh(req, res, next) {
    try {
      const { refreshToken } = req.body;
      if (!refreshToken) {
        return res.status(400).json({
          success: false,
          message: 'Refresh token is required.'
        });
      }

      const { verifyRefreshToken } = require('../utils/jwt');
      const verification = verifyRefreshToken(refreshToken);
      if (!verification.valid) {
        return res.status(401).json({
          success: false,
          message: 'Invalid or expired refresh token.'
        });
      }

      const { userId } = verification.payload;
      const [userRows] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.role, u.account_status,
                p.full_name, p.username, p.profile_image
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.id = ?`,
        [userId]
      );

      if (userRows.length === 0 || userRows[0].account_status !== ACCOUNT_STATUS.ACTIVE) {
        return res.status(403).json({
          success: false,
          message: 'User account is inactive or not found.'
        });
      }

      const user = userRows[0];
      const tokenPayload = { userId: user.id, uuid: user.uuid, email: user.email, role: user.role };
      const newAccessToken = generateAccessToken(tokenPayload);

      return res.status(200).json({
        success: true,
        message: 'Token refreshed successfully.',
        data: {
          accessToken: newAccessToken
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/auth/logout
  static async logout(req, res, next) {
    try {
      const userId = req.user.userId;
      // Mark active sessions revoked or remove
      await pool.query(
        'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ? AND revoked_at IS NULL',
        [userId]
      );

      // Set user offline
      await pool.query(
        'UPDATE user_profiles SET is_online = FALSE, last_seen = NOW() WHERE user_id = ?',
        [userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Logged out successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/auth/logout-all
  static async logoutAll(req, res, next) {
    try {
      const userId = req.user.userId;
      // Invalidate all active sessions for this user
      await pool.query(
        'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ? AND revoked_at IS NULL',
        [userId]
      );

      // Set user offline
      await pool.query(
        'UPDATE user_profiles SET is_online = FALSE, last_seen = NOW() WHERE user_id = ?',
        [userId]
      );

      return res.status(200).json({
        success: true,
        message: 'All device sessions invalidated successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/auth/sessions

  static async getSessions(req, res, next) {
    try {
      const userId = req.user.userId;
      const [sessions] = await pool.query(
        `SELECT id, device_name, device_type, ip_address, user_agent, created_at, expires_at, revoked_at
         FROM user_sessions
         WHERE user_id = ?
         ORDER BY created_at DESC`,
        [userId]
      );

      return res.status(200).json({
        success: true,
        data: { sessions }
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/auth/sessions/:id
  static async revokeSession(req, res, next) {
    try {
      const userId = req.user.userId;
      const sessionId = req.params.id;

      await pool.query(
        'UPDATE user_sessions SET revoked_at = NOW() WHERE id = ? AND user_id = ?',
        [sessionId, userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Session revoked successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/auth/change-password
  static async changePassword(req, res, next) {
    try {
      const userId = req.user.userId;
      const { currentPassword, newPassword } = req.body;

      if (!currentPassword || !newPassword) {
        return res.status(400).json({
          success: false,
          message: 'Both current password and new password are required.'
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
        return res.status(400).json({ success: false, message: 'Invalid current password.' });
      }

      // Update password column with plain text password as requested
      await pool.query('UPDATE users SET password_hash = ? WHERE id = ?', [newPassword, userId]);

      // Revoke all existing sessions for security
      await pool.query(
        'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ? AND revoked_at IS NULL',
        [userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Password changed successfully. Please log in again.'
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/auth/forgot-password
  static async requestPasswordReset(req, res, next) {
    try {
      const { email } = req.body;
      if (!email) {
        return res.status(400).json({ success: false, message: 'Email address is required.' });
      }

      const normalizedEmail = email.toLowerCase().trim();
      const [users] = await pool.query(
        'SELECT id, email FROM users WHERE email = ? AND account_status = ?',
        [normalizedEmail, ACCOUNT_STATUS.ACTIVE]
      );

      // Generic response to avoid leaking account existence
      const genericMsg = 'If the email exists in our system, a password reset token has been generated.';

      if (users.length === 0) {
        return res.status(200).json({ success: true, message: genericMsg });
      }

      const user = users[0];
      const crypto = require('crypto');
      // Generate cryptographically secure random token
      const rawToken = crypto.randomBytes(32).toString('hex');
      const tokenHash = crypto.createHash('sha256').update(rawToken).digest('hex');

      // Expires in 1 hour
      const expiresAt = new Date(Date.now() + 60 * 60 * 1000);

      // Invalidate any previously active tokens
      await pool.query(
        'UPDATE password_reset_tokens SET used_at = NOW() WHERE user_id = ? AND used_at IS NULL',
        [user.id]
      );

      // Save token hash
      await pool.query(
        'INSERT INTO password_reset_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)',
        [user.id, tokenHash, expiresAt]
      );

      return res.status(200).json({
        success: true,
        message: genericMsg,
        data: {
          resetToken: rawToken
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/auth/reset-password
  static async resetPassword(req, res, next) {
    try {
      const { token, newPassword } = req.body;

      if (!token || !newPassword) {
        return res.status(400).json({
          success: false,
          message: 'Reset token and new password are required.'
        });
      }

      if (newPassword.length < 6) {
        return res.status(400).json({
          success: false,
          message: 'Password must be at least 6 characters long.'
        });
      }

      const crypto = require('crypto');
      const tokenHash = crypto.createHash('sha256').update(token).digest('hex');

      const [tokenRows] = await pool.query(
        `SELECT id, user_id, expires_at, used_at 
         FROM password_reset_tokens 
         WHERE token_hash = ?`,
        [tokenHash]
      );

      if (tokenRows.length === 0) {
        return res.status(400).json({
          success: false,
          message: 'Invalid or expired password reset token.'
        });
      }

      const tokenRecord = tokenRows[0];

      if (tokenRecord.used_at) {
        return res.status(400).json({
          success: false,
          message: 'This reset token has already been used.'
        });
      }

      if (new Date(tokenRecord.expires_at) < new Date()) {
        return res.status(400).json({
          success: false,
          message: 'Password reset token has expired. Please request a new one.'
        });
      }

      // Update password column with plain text password as requested
      await pool.query('UPDATE users SET password_hash = ? WHERE id = ?', [newPassword, tokenRecord.user_id]);
      await pool.query('UPDATE password_reset_tokens SET used_at = NOW() WHERE id = ?', [tokenRecord.id]);

      // Revoke all existing sessions
      await pool.query(
        'UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ? AND revoked_at IS NULL',
        [tokenRecord.user_id]
      );

      return res.status(200).json({
        success: true,
        message: 'Password reset successfully. You can now log in with your new password.'
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = AuthController;
