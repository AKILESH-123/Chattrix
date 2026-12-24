const pool = require('../config/database');
const bcrypt = require('bcryptjs');
const { generateAccessToken, generateRefreshToken } = require('../utils/jwt');
const { USER_ROLES, ACCOUNT_STATUS } = require('../config/constants');

class AdminController {
  // POST /api/v1/admin/login
  static async login(req, res, next) {
    try {
      const { email, password } = req.body;

      if (!email || !password) {
        return res.status(400).json({ success: false, message: 'Email and password are required.' });
      }

      const [rows] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.password_hash, u.role, u.account_status,
                p.full_name, p.username
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.email = ? AND u.role = 'ADMIN'`,
        [email.toLowerCase().trim()]
      );

      console.log('[ADMIN LOGIN] Email:', email.toLowerCase().trim());
      console.log('[ADMIN LOGIN] Matching users:', rows.length);

      if (rows.length === 0) {
        return res.status(401).json({ success: false, message: 'Invalid admin credentials.' });
      }

      const admin = rows[0];
      let isMatch = (admin.password_hash === password);
      if (!isMatch && admin.password_hash && admin.password_hash.startsWith('$2')) {
        isMatch = await bcrypt.compare(password, admin.password_hash);
      }
      console.log('[ADMIN LOGIN] Password matched:', isMatch);
      if (!isMatch) {
        return res.status(401).json({ success: false, message: 'Invalid admin credentials.' });
      }

      const tokenPayload = { userId: admin.id, uuid: admin.uuid, email: admin.email, role: 'ADMIN' };
      const accessToken = generateAccessToken(tokenPayload);

      return res.status(200).json({
        success: true,
        message: 'Admin authenticated successfully.',
        data: {
          admin: {
            id: admin.id,
            uuid: admin.uuid,
            email: admin.email,
            role: admin.role,
            fullName: admin.full_name
          },
          token: accessToken
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/dashboard
  static async getDashboardStats(req, res, next) {
    try {
      // Live queries from real MySQL database
      const [[usersCount]] = await pool.query('SELECT COUNT(*) as total FROM users');
      const [[activeUsersCount]] = await pool.query("SELECT COUNT(*) as total FROM users WHERE account_status = 'ACTIVE'");
      const [[newUsersToday]] = await pool.query('SELECT COUNT(*) as total FROM users WHERE DATE(created_at) = CURDATE()');
      const [[totalMessages]] = await pool.query('SELECT COUNT(*) as total FROM messages');
      const [[messagesToday]] = await pool.query('SELECT COUNT(*) as total FROM messages WHERE DATE(created_at) = CURDATE()');
      const [[totalConversations]] = await pool.query('SELECT COUNT(*) as total FROM conversations');
      const [[voiceCalls]] = await pool.query("SELECT COUNT(*) as total FROM calls WHERE call_type = 'VOICE'");
      const [[videoCalls]] = await pool.query("SELECT COUNT(*) as total FROM calls WHERE call_type = 'VIDEO'");
      const [[pendingReports]] = await pool.query("SELECT COUNT(*) as total FROM reports WHERE status = 'PENDING'");
      const [[storageUsage]] = await pool.query('SELECT IFNULL(SUM(file_size), 0) as totalBytes FROM media_files');

      // Weekly message volume chart data
      const [weeklyMessages] = await pool.query(
        `SELECT DATE(created_at) as date, COUNT(*) as count 
         FROM messages 
         WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) 
         GROUP BY DATE(created_at) 
         ORDER BY date ASC`
      );

      return res.status(200).json({
        success: true,
        data: {
          metrics: {
            totalUsers: usersCount.total,
            activeUsers: activeUsersCount.total,
            newUsersToday: newUsersToday.total,
            totalMessages: totalMessages.total,
            messagesToday: messagesToday.total,
            totalConversations: totalConversations.total,
            voiceCalls: voiceCalls.total,
            videoCalls: videoCalls.total,
            pendingReports: pendingReports.total,
            storageUsageBytes: storageUsage.totalBytes
          },
          charts: {
            weeklyMessages
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/users
  static async getUsers(req, res, next) {
    try {
      const page = parseInt(req.query.page || '1', 10);
      const limit = parseInt(req.query.limit || '20', 10);
      const offset = (page - 1) * limit;
      const search = req.query.search ? `%${req.query.search.trim()}%` : null;
      const status = req.query.status || null;

      let query = `
        SELECT u.id, u.uuid, u.email, u.role, u.account_status, u.created_at, u.last_login_at,
               p.full_name, p.username, p.phone_number, p.profile_image, p.is_online,
               (SELECT COUNT(*) FROM messages m WHERE m.sender_id = u.id) as message_count,
               (SELECT COUNT(*) FROM calls c WHERE c.caller_id = u.id) as call_count
        FROM users u
        LEFT JOIN user_profiles p ON u.id = p.user_id
        WHERE 1=1
      `;
      const params = [];

      if (search) {
        query += ' AND (u.email LIKE ? OR p.full_name LIKE ? OR p.username LIKE ?)';
        params.push(search, search, search);
      }
      if (status) {
        query += ' AND u.account_status = ?';
        params.push(status);
      }

      query += ' ORDER BY u.created_at DESC LIMIT ? OFFSET ?';
      params.push(limit, offset);

      const [users] = await pool.query(query, params);
      const [[{ total }]] = await pool.query('SELECT COUNT(*) as total FROM users');

      return res.status(200).json({
        success: true,
        data: {
          users,
          pagination: {
            page,
            limit,
            total,
            totalPages: Math.ceil(total / limit)
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/users/:id
  static async getUserDetails(req, res, next) {
    try {
      const targetUserId = req.params.id;

      const [rows] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.role, u.account_status, u.created_at, u.last_login_at,
                p.full_name, p.username, p.phone_number, p.profile_image, p.about, p.is_online, p.last_seen
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.id = ?`,
        [targetUserId]
      );

      if (rows.length === 0) {
        return res.status(404).json({ success: false, message: 'User not found.' });
      }

      const user = rows[0];

      // Sessions
      const [sessions] = await pool.query('SELECT * FROM user_sessions WHERE user_id = ? ORDER BY created_at DESC', [targetUserId]);

      // Conversation count
      const [[{ convCount }]] = await pool.query('SELECT COUNT(*) as convCount FROM conversation_members WHERE user_id = ?', [targetUserId]);

      // Message count
      const [[{ msgCount }]] = await pool.query('SELECT COUNT(*) as msgCount FROM messages WHERE sender_id = ?', [targetUserId]);

      // Calls count
      const [[{ callCount }]] = await pool.query('SELECT COUNT(*) as callCount FROM call_participants WHERE user_id = ?', [targetUserId]);

      // Reports filed against user
      const [reports] = await pool.query('SELECT * FROM reports WHERE reported_user_id = ? ORDER BY created_at DESC', [targetUserId]);

      return res.status(200).json({
        success: true,
        data: {
          user,
          sessions,
          stats: {
            conversationCount: convCount,
            messageCount: msgCount,
            callCount: callCount,
            reportsCount: reports.length
          },
          reports
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/admin/users/:id/status
  static async updateUserStatus(req, res, next) {
    try {
      const targetUserId = req.params.id;
      const adminId = req.user?.userId || 0;
      const { status, reason = null, durationHours = null } = req.body; // 'ACTIVE', 'BLOCKED', 'SUSPENDED', 'DELETED'

      if (!['ACTIVE', 'BLOCKED', 'SUSPENDED', 'DELETED'].includes(status)) {
        return res.status(400).json({ success: false, message: 'Invalid status value.' });
      }

      // Check if target user is an ADMIN
      const [targetUsers] = await pool.query('SELECT id, role, account_status FROM users WHERE id = ?', [targetUserId]);
      if (targetUsers.length === 0) {
        return res.status(404).json({ success: false, message: 'User not found.' });
      }
      const previousStatus = targetUsers[0].account_status;
      if (targetUsers[0].role === 'ADMIN' && status !== 'ACTIVE') {
        return res.status(400).json({
          success: false,
          message: 'Admin accounts cannot be blocked or suspended.'
        });
      }

      await pool.query('UPDATE users SET account_status = ? WHERE id = ?', [status, targetUserId]);

      // Track restrictions & expiry
      let expiresAt = null;
      if (status === 'SUSPENDED' || status === 'BLOCKED') {
        await pool.query(
          'UPDATE user_restrictions SET is_active = FALSE WHERE user_id = ? AND is_active = TRUE',
          [targetUserId]
        );
        if (status === 'SUSPENDED' && durationHours && Number(durationHours) > 0) {
          expiresAt = new Date(Date.now() + Number(durationHours) * 3600 * 1000);
        }
        await pool.query(
          `INSERT INTO user_restrictions (user_id, admin_id, restriction_type, reason, expires_at, is_active)
           VALUES (?, ?, ?, ?, ?, TRUE)`,
          [targetUserId, adminId, status, reason, expiresAt]
        );
      } else if (status === 'ACTIVE') {
        await pool.query(
          'UPDATE user_restrictions SET is_active = FALSE WHERE user_id = ? AND is_active = TRUE',
          [targetUserId]
        );
      }

      // If blocked/suspended/deleted, revoke all active sessions immediately
      if (status !== 'ACTIVE') {
        await pool.query('UPDATE user_sessions SET revoked_at = NOW() WHERE user_id = ?', [targetUserId]);
      }

      // Record immutable audit log
      await pool.query(
        `INSERT INTO admin_audit_logs (admin_id, action, target_type, target_id, reason, metadata)
         VALUES (?, ?, 'USER', ?, ?, ?)`,
        [
          adminId,
          `USER_STATUS_${status}`,
          targetUserId,
          reason,
          JSON.stringify({ previousStatus, newStatus: status, expiresAt })
        ]
      );

      return res.status(200).json({
        success: true,
        message: `User status changed to ${status}.`,
        data: { status, expiresAt }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/admin/users/:id/email
  static async sendUserEmail(req, res, next) {
    try {
      const targetUserId = req.params.id;
      const adminId = req.user?.userId || 0;
      const { subject, message, template = 'custom' } = req.body;

      if (!subject || !message) {
        return res.status(400).json({
          success: false,
          message: 'Subject and message are required.'
        });
      }

      const [users] = await pool.query('SELECT id, email FROM users WHERE id = ?', [targetUserId]);
      if (users.length === 0) {
        return res.status(404).json({ success: false, message: 'User not found.' });
      }
      const recipient = users[0].email;

      if (!process.env.SMTP_HOST || !process.env.SMTP_USER || !process.env.SMTP_PASS) {
        return res.status(503).json({
          success: false,
          message: 'SMTP email is not configured on the server. Set SMTP_HOST, SMTP_USER, and SMTP_PASS in Render Environment Variables.'
        });
      }

      let nodemailer;
      try {
        nodemailer = require('nodemailer');
      } catch {
        return res.status(503).json({
          success: false,
          message: 'nodemailer package is not installed on the backend. Run npm install nodemailer in backend/.'
        });
      }

      const transporter = nodemailer.createTransport({
        host: process.env.SMTP_HOST,
        port: parseInt(process.env.SMTP_PORT || '587', 10),
        secure: process.env.SMTP_SECURE === 'true',
        auth: {
          user: process.env.SMTP_USER,
          pass: process.env.SMTP_PASS
        }
      });

      await transporter.sendMail({
        from: process.env.SMTP_FROM || process.env.SMTP_USER,
        to: recipient,
        subject: String(subject).trim(),
        text: String(message).trim()
      });

      await pool.query(
        `INSERT INTO admin_audit_logs (admin_id, action, target_type, target_id, reason, metadata)
         VALUES (?, 'SEND_USER_EMAIL', 'USER', ?, ?, ?)`,
        [
          adminId,
          targetUserId,
          String(subject).trim(),
          JSON.stringify({ template, recipient })
        ]
      );

      return res.status(200).json({
        success: true,
        message: `Email sent to ${recipient}.`
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/audit-logs
  static async getAuditLogs(req, res, next) {
    try {
      const limit = Math.min(parseInt(req.query.limit || '50', 10), 200);
      const [logs] = await pool.query(
        `SELECT l.id, l.admin_id, u.email AS admin_email, l.action, l.target_type,
                l.target_id, l.reason, l.metadata, l.created_at
         FROM admin_audit_logs l
         LEFT JOIN users u ON l.admin_id = u.id
         ORDER BY l.created_at DESC
         LIMIT ?`,
        [limit]
      );
      return res.status(200).json({
        success: true,
        data: { logs }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/reports
  static async getReports(req, res, next) {
    try {
      const [reports] = await pool.query(
        `SELECT r.*,
                reporter_p.full_name as reporter_name, reporter_p.username as reporter_username,
                reported_p.full_name as reported_name, reported_p.username as reported_username,
                m.message_text as reported_message_text
         FROM reports r
         LEFT JOIN user_profiles reporter_p ON r.reporter_id = reporter_p.user_id
         LEFT JOIN user_profiles reported_p ON r.reported_user_id = reported_p.user_id
         LEFT JOIN messages m ON r.message_id = m.id
         ORDER BY r.created_at DESC`
      );

      return res.status(200).json({
        success: true,
        data: { reports }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/admin/reports/:id
  static async updateReportStatus(req, res, next) {
    try {
      const reportId = req.params.id;
      const { status, adminNotes } = req.body; // 'PENDING', 'REVIEWING', 'RESOLVED', 'DISMISSED'

      await pool.query(
        `UPDATE reports 
         SET status = ?, admin_notes = ?, reviewed_at = NOW() 
         WHERE id = ?`,
        [status, adminNotes || null, reportId]
      );

      return res.status(200).json({
        success: true,
        message: 'Report status updated.'
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/calls (Call Analytics)
  static async getCallAnalytics(req, res, next) {
    try {
      const [[stats]] = await pool.query(`
        SELECT 
          COUNT(*) as totalCalls,
          SUM(CASE WHEN call_type = 'VOICE' THEN 1 ELSE 0 END) as voiceCalls,
          SUM(CASE WHEN call_type = 'VIDEO' THEN 1 ELSE 0 END) as videoCalls,
          SUM(CASE WHEN status = 'CONNECTED' OR status = 'ENDED' THEN 1 ELSE 0 END) as completedCalls,
          SUM(CASE WHEN status = 'MISSED' THEN 1 ELSE 0 END) as missedCalls,
          SUM(CASE WHEN status = 'REJECTED' THEN 1 ELSE 0 END) as rejectedCalls,
          IFNULL(AVG(duration), 0) as averageDurationSeconds
        FROM calls
      `);

      const [recentCalls] = await pool.query(`
        SELECT c.*, caller_p.full_name as caller_name
        FROM calls c
        JOIN user_profiles caller_p ON c.caller_id = caller_p.user_id
        ORDER BY c.created_at DESC
        LIMIT 50
      `);

      return res.status(200).json({
        success: true,
        data: {
          stats: {
            totalCalls: stats.totalCalls || 0,
            voiceCalls: stats.voiceCalls || 0,
            videoCalls: stats.videoCalls || 0,
            completedCalls: stats.completedCalls || 0,
            missedCalls: stats.missedCalls || 0,
            rejectedCalls: stats.rejectedCalls || 0,
            averageDurationSeconds: Math.round(stats.averageDurationSeconds || 0)
          },
          recentCalls
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/settings
  static async getSettings(req, res, next) {
    try {
      const [settings] = await pool.query('SELECT * FROM system_settings');
      return res.status(200).json({
        success: true,
        data: { settings }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/admin/settings
  static async updateSettings(req, res, next) {
    try {
      const { settings } = req.body; // [{ key, value }]
      if (Array.isArray(settings)) {
        for (const s of settings) {
          await pool.query(
            'UPDATE system_settings SET setting_value = ? WHERE setting_key = ?',
            [String(s.value), s.key]
          );
        }
      }
      return res.status(200).json({
        success: true,
        message: 'System settings updated.'
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/conversations (Privacy-safe metadata only; no message content exposed)
  static async getConversations(req, res, next) {
    try {
      const search = (req.query.search || '').trim();
      const typeFilter = (req.query.type || '').trim().toUpperCase();
      const whereClauses = [];
      const params = [];

      if (typeFilter === 'DIRECT' || typeFilter === 'GROUP') {
        whereClauses.push('c.conversation_type = ?');
        params.push(typeFilter);
      }

      if (search) {
        whereClauses.push(
          `(c.name LIKE ? OR CAST(c.id AS CHAR) = ? OR EXISTS (
              SELECT 1 FROM conversation_members cm_s
              JOIN users u_s ON cm_s.user_id = u_s.id
              LEFT JOIN user_profiles p_s ON u_s.id = p_s.user_id
              WHERE cm_s.conversation_id = c.id
                AND (u_s.email LIKE ? OR p_s.full_name LIKE ?)
            ))`
        );
        const like = `%${search}%`;
        params.push(like, search, like, like);
      }

      const whereSql = whereClauses.length ? `WHERE ${whereClauses.join(' AND ')}` : '';

      const [convs] = await pool.query(
        `SELECT
           c.id, c.uuid, c.conversation_type, c.name, c.group_image,
           c.created_at, c.updated_at,
           (SELECT COUNT(*) FROM conversation_members cm WHERE cm.conversation_id = c.id AND cm.left_at IS NULL) AS member_count,
           (SELECT COUNT(*) FROM messages m WHERE m.conversation_id = c.id) AS message_count,
           (SELECT MAX(m.created_at) FROM messages m WHERE m.conversation_id = c.id) AS last_message_at
         FROM conversations c
         ${whereSql}
         ORDER BY IFNULL((SELECT MAX(m2.created_at) FROM messages m2 WHERE m2.conversation_id = c.id), c.updated_at) DESC
         LIMIT 100`,
        params
      );

      let participantsByConv = {};
      if (convs.length > 0) {
        const ids = convs.map(c => c.id);
        const [members] = await pool.query(
          `SELECT cm.conversation_id, u.id AS user_id, u.email,
                  p.full_name, p.username, p.profile_image, p.is_online, cm.role
           FROM conversation_members cm
           JOIN users u ON cm.user_id = u.id
           LEFT JOIN user_profiles p ON u.id = p.user_id
           WHERE cm.conversation_id IN (?) AND cm.left_at IS NULL`,
          [ids]
        );
        for (const m of members) {
          if (!participantsByConv[m.conversation_id]) {
            participantsByConv[m.conversation_id] = [];
          }
          participantsByConv[m.conversation_id].push(m);
        }
      }

      const enriched = convs.map(c => ({
        ...c,
        participants: participantsByConv[c.id] || []
      }));

      return res.status(200).json({
        success: true,
        data: { conversations: enriched }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/admin/database (Read-only TiDB/MySQL health & schema diagnostics)
  static async getDatabaseHealth(req, res, next) {
    try {
      const startTime = Date.now();
      const [[meta]] = await pool.query('SELECT VERSION() AS version, DATABASE() AS db');
      const latencyMs = Date.now() - startTime;

      const [tableRows] = await pool.query(
        `SELECT
           TABLE_NAME AS name,
           TABLE_ROWS AS estimatedRows,
           IFNULL(DATA_LENGTH, 0) AS dataBytes,
           IFNULL(INDEX_LENGTH, 0) AS indexBytes,
           ENGINE AS engine
         FROM INFORMATION_SCHEMA.TABLES
         WHERE TABLE_SCHEMA = DATABASE()
         ORDER BY TABLE_NAME ASC`
      );

      const requiredTables = [
        'users',
        'user_profiles',
        'user_sessions',
        'media_files',
        'conversations',
        'conversation_members',
        'messages',
        'contacts',
        'contact_requests',
        'blocked_users',
        'calls',
        'call_participants',
        'notifications',
        'reports',
        'admin_users',
        'admin_sessions',
        'system_settings',
        'user_settings'
      ];

      const existingTableNames = new Set(tableRows.map(t => t.name));
      const missingTables = requiredTables.filter(t => !existingTableNames.has(t));

      const requiredColumns = [
        { table: 'messages', column: 'expires_at' },
        { table: 'conversations', column: 'disappearing_duration' },
        { table: 'conversations', column: 'theme_preference' },
        { table: 'conversation_members', column: 'muted_until' },
        { table: 'calls', column: 'end_reason' }
      ];

      const [colRows] = await pool.query(
        `SELECT TABLE_NAME AS tableName, COLUMN_NAME AS columnName
         FROM INFORMATION_SCHEMA.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE()
           AND TABLE_NAME IN ('messages', 'conversations', 'conversation_members', 'calls')`
      );
      const colSet = new Set(colRows.map(c => `${c.tableName}.${c.columnName}`));
      const missingColumns = requiredColumns
        .filter(rc => !colSet.has(`${rc.table}.${rc.column}`))
        .map(rc => `${rc.table}.${rc.column}`);

      const totalSizeBytes = tableRows.reduce(
        (sum, t) => sum + Number(t.dataBytes || 0) + Number(t.indexBytes || 0),
        0
      );

      return res.status(200).json({
        success: true,
        data: {
          status: 'connected',
          provider: (process.env.DB_PROVIDER || 'local').toUpperCase(),
          database: meta.db,
          version: meta.version,
          latencyMs,
          tableCount: tableRows.length,
          totalSizeBytes,
          pool: {
            connectionLimit: parseInt(process.env.DB_CONNECTION_LIMIT || '10', 10)
          },
          schemaHealth: {
            healthy: missingTables.length === 0 && missingColumns.length === 0,
            requiredTablesCount: requiredTables.length,
            missingTables,
            missingColumns
          },
          tables: tableRows.map(t => ({
            name: t.name,
            estimatedRows: Number(t.estimatedRows || 0),
            sizeBytes: Number(t.dataBytes || 0) + Number(t.indexBytes || 0),
            engine: t.engine || 'InnoDB'
          })),
          checkedAt: new Date().toISOString()
        }
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * DELETE /api/v1/admin/users/:id
   * Permanently removes a user from TiDB, removes them from other users' contacts,
   * clears related tokens/requests/restrictions, and allows re-registration with the same email.
   */
  static async deleteUser(req, res, next) {
    const conn = await pool.getConnection();
    try {
      const targetUserId = parseInt(req.params.id, 10);
      const adminId = req.admin?.id || req.user?.userId || 0;

      if (!targetUserId) {
        conn.release();
        return res.status(400).json({ success: false, message: 'Invalid user ID.' });
      }
      if (adminId && targetUserId === Number(adminId)) {
        conn.release();
        return res.status(400).json({ success: false, message: 'You cannot delete your own account.' });
      }

      const [existing] = await conn.query('SELECT * FROM users WHERE id = ?', [targetUserId]);
      if (existing.length === 0) {
        conn.release();
        return res.status(404).json({ success: false, message: 'User not found.' });
      }
      const user = existing[0];
      const userLabel = user.full_name || user.display_name || user.name || user.username || user.email;

      // Must be set on the session BEFORE starting the transaction in TiDB/MySQL
      await conn.query('SET FOREIGN_KEY_CHECKS = 0');
      await conn.beginTransaction();

      // Helper to ignore optional tables/columns that may not exist
      const safeDelete = async (sql, params) => {
        try {
          await conn.query(sql, params);
        } catch (err) {
          console.warn('[deleteUser safeDelete skip]', err.code, err.message);
        }
      };

      // Remove from other users' contacts & contact requests
      await safeDelete('DELETE FROM contacts WHERE user_id = ? OR contact_user_id = ?', [targetUserId, targetUserId]);
      await safeDelete('DELETE FROM contact_requests WHERE sender_id = ? OR receiver_id = ?', [targetUserId, targetUserId]);
      await safeDelete('DELETE FROM blocked_users WHERE blocker_id = ? OR blocked_id = ?', [targetUserId, targetUserId]);

      // Remove tokens, preferences, restrictions, notifications, reports
      await safeDelete('DELETE FROM user_device_tokens WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM user_notification_preferences WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM user_restrictions WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM notifications WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM refresh_tokens WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM user_sessions WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM reports WHERE reporter_id = ? OR reported_user_id = ?', [targetUserId, targetUserId]);

      // Remove calls & conversation memberships
      await safeDelete('DELETE FROM call_participants WHERE user_id = ?', [targetUserId]);
      await safeDelete('DELETE FROM calls WHERE caller_id = ? OR callee_id = ?', [targetUserId, targetUserId]);
      await safeDelete('DELETE FROM conversation_members WHERE user_id = ?', [targetUserId]);

      // Finally remove the user so they can sign up again with the same email
      await conn.query('DELETE FROM users WHERE id = ?', [targetUserId]);

      // Audit log (best effort)
      await safeDelete(
        `INSERT INTO admin_audit_logs (admin_id, action, target_type, target_id, reason, metadata)
         VALUES (?, 'DELETE_USER', 'user', ?, 'Admin permanently removed user', ?)`,
        [adminId, targetUserId, JSON.stringify({ email: user.email, name: userLabel })]
      );

      await conn.commit();
      await conn.query('SET FOREIGN_KEY_CHECKS = 1');
      conn.release();

      // Disconnect live sockets if available
      const io = req.app.get('io');
      if (io) {
        io.emit('user:deleted', { userId: targetUserId });
      }

      return res.status(200).json({
        success: true,
        message: `User "${userLabel}" permanently removed from database and contacts.`
      });
    } catch (error) {
      console.error('[deleteUser ERROR]', error.code, error.message);
      try { await conn.rollback(); } catch (_) {}
      try { await conn.query('SET FOREIGN_KEY_CHECKS = 1'); } catch (_) {}
      try { conn.release(); } catch (_) {}
      return res.status(500).json({
        success: false,
        message: error.sqlMessage || error.message || 'Failed to delete user.'
      });
    }
  }
}

module.exports = AdminController;
