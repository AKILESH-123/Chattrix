const pool = require('../config/database');

class ContactController {
  // GET /api/v1/contacts
  static async getContacts(req, res, next) {
    try {
      const userId = req.user.userId;

      const [contacts] = await pool.query(
        `SELECT c.id as contact_id, c.custom_name, c.created_at as added_at,
                u.id as user_id, u.uuid, u.email,
                p.full_name, p.username, p.phone_number, p.profile_image, p.about, p.is_online, p.last_seen
         FROM contacts c
         JOIN users u ON c.contact_user_id = u.id
         JOIN user_profiles p ON u.id = p.user_id
         WHERE c.user_id = ? AND u.account_status = 'ACTIVE'
         ORDER BY p.full_name ASC`,
        [userId]
      );

      return res.status(200).json({
        success: true,
        data: { contacts }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/contacts
  static async addContact(req, res, next) {
    try {
      const userId = req.user.userId;
      const { contactUserId, customName } = req.body;

      if (!contactUserId) {
        return res.status(400).json({ success: false, message: 'contactUserId is required.' });
      }

      if (parseInt(contactUserId, 10) === userId) {
        return res.status(400).json({ success: false, message: 'You cannot add yourself as a contact.' });
      }

      await pool.query(
        `INSERT INTO contacts (user_id, contact_user_id, custom_name)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE custom_name = VALUES(custom_name)`,
        [userId, contactUserId, customName || null]
      );

      return res.status(201).json({
        success: true,
        message: 'Contact saved.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/contacts/:contactUserId
  static async deleteContact(req, res, next) {
    try {
      const userId = req.user.userId;
      const contactUserId = req.params.contactUserId;

      await pool.query(
        'DELETE FROM contacts WHERE user_id = ? AND contact_user_id = ?',
        [userId, contactUserId]
      );

      return res.status(200).json({
        success: true,
        message: 'Contact removed.'
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/users/:id/block
  static async blockUser(req, res, next) {
    try {
      const blockerId = req.user.userId;
      const blockedUserId = req.params.id;

      if (parseInt(blockedUserId, 10) === blockerId) {
        return res.status(400).json({ success: false, message: 'You cannot block yourself.' });
      }

      await pool.query(
        'INSERT IGNORE INTO blocked_users (blocker_id, blocked_user_id) VALUES (?, ?)',
        [blockerId, blockedUserId]
      );

      return res.status(200).json({
        success: true,
        message: 'User blocked successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/users/:id/block (Unblock)
  static async unblockUser(req, res, next) {
    try {
      const blockerId = req.user.userId;
      const blockedUserId = req.params.id;

      await pool.query(
        'DELETE FROM blocked_users WHERE blocker_id = ? AND blocked_user_id = ?',
        [blockerId, blockedUserId]
      );

      return res.status(200).json({
        success: true,
        message: 'User unblocked successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/users/blocked
  static async getBlockedUsers(req, res, next) {
    try {
      const userId = req.user.userId;

      const [blocked] = await pool.query(
        `SELECT bu.blocked_user_id, bu.created_at,
                u.uuid, u.email, p.full_name, p.username, p.profile_image
         FROM blocked_users bu
         JOIN users u ON bu.blocked_user_id = u.id
         JOIN user_profiles p ON u.id = p.user_id
         WHERE bu.blocker_id = ?`,
        [userId]
      );

      return res.status(200).json({
        success: true,
        data: { blockedUsers: blocked }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/contacts/add-by-email (Core Feature: Search by email & send contact request)
  static async addContactByEmail(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const { email } = req.body;

      if (!email || !email.trim()) {
        return res.status(400).json({ success: false, message: 'Email is required.' });
      }

      const cleanEmail = email.trim().toLowerCase();

      // Find user by email
      const [users] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.account_status,
                p.full_name, p.username, p.profile_image, p.about, p.is_online
         FROM users u
         JOIN user_profiles p ON u.id = p.user_id
         WHERE LOWER(u.email) = ? AND u.account_status = 'ACTIVE'`,
        [cleanEmail]
      );

      if (users.length === 0) {
        return res.status(404).json({
          success: false,
          code: 'USER_NOT_FOUND',
          message: 'No user found with this email address.'
        });
      }

      const targetUser = users[0];

      // 1. Cannot add yourself
      if (targetUser.id === currentUserId) {
        return res.status(400).json({
          success: false,
          code: 'CANNOT_ADD_SELF',
          message: 'You cannot add yourself as a contact.'
        });
      }

      // 2. Check if blocked
      const [blocked] = await pool.query(
        `SELECT 1 FROM blocked_users 
         WHERE (blocker_id = ? AND blocked_user_id = ?) 
            OR (blocker_id = ? AND blocked_user_id = ?)`,
        [currentUserId, targetUser.id, targetUser.id, currentUserId]
      );

      if (blocked.length > 0) {
        return res.status(403).json({
          success: false,
          code: 'USER_BLOCKED',
          message: 'This user is blocked or has blocked you.'
        });
      }

      // 3. Check if already in contacts
      const [existingContact] = await pool.query(
        'SELECT 1 FROM contacts WHERE user_id = ? AND contact_user_id = ?',
        [currentUserId, targetUser.id]
      );

      if (existingContact.length > 0) {
        return res.status(400).json({
          success: false,
          code: 'ALREADY_CONTACT',
          message: 'This person is already in your contacts.'
        });
      }

      // 4. Check if a request is already pending
      const [existingReq] = await pool.query(
        'SELECT id, status, sender_id FROM contact_requests WHERE (sender_id = ? AND receiver_id = ?) OR (sender_id = ? AND receiver_id = ?)',
        [currentUserId, targetUser.id, targetUser.id, currentUserId]
      );

      if (existingReq.length > 0) {
        const reqItem = existingReq[0];
        if (reqItem.status === 'PENDING') {
          return res.status(400).json({
            success: false,
            code: 'REQUEST_PENDING',
            message: reqItem.sender_id === currentUserId
              ? 'Contact request already sent and pending.'
              : 'This user has already sent you a contact request.'
          });
        }
      }

      // Insert or update contact request
      const [insertResult] = await pool.query(
        `INSERT INTO contact_requests (sender_id, receiver_id, status)
         VALUES (?, ?, 'PENDING')
         ON DUPLICATE KEY UPDATE status = 'PENDING', updated_at = NOW()`,
        [currentUserId, targetUser.id]
      );

      // Real-time socket notification to receiver
      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io) {
          const [senderProfiles] = await pool.query(
            `SELECT u.id, u.uuid, u.email, p.full_name, p.username, p.profile_image, p.about
             FROM users u
             JOIN user_profiles p ON u.id = p.user_id
             WHERE u.id = ?`,
            [currentUserId]
          );
          const senderInfo = senderProfiles[0] || {};
          io.to(`user_${targetUser.id}`).emit('contact_request_received', {
            requestId: insertResult.insertId,
            sender: {
              id: senderInfo.id,
              userId: senderInfo.id,
              uuid: senderInfo.uuid,
              email: senderInfo.email,
              fullName: senderInfo.full_name,
              username: senderInfo.username,
              profileImage: senderInfo.profile_image,
              about: senderInfo.about
            }
          });
        }
      } catch (err) {
        console.error('[Contact Socket Error]', err.message);
      }

      return res.status(200).json({
        success: true,
        message: 'Contact request sent successfully.',
        data: {
          contact: {
            userId: targetUser.id,
            uuid: targetUser.uuid,
            fullName: targetUser.full_name,
            username: targetUser.username,
            email: targetUser.email,
            profileImage: targetUser.profile_image,
            isOnline: Boolean(targetUser.is_online)
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/contacts/requests
  static async getContactRequests(req, res, next) {
    try {
      const currentUserId = req.user.userId;

      // Incoming pending requests
      const [incoming] = await pool.query(
        `SELECT cr.id as request_id, cr.created_at, cr.status,
                u.id as user_id, u.uuid, u.email,
                p.full_name, p.username, p.profile_image, p.about, p.is_online
         FROM contact_requests cr
         JOIN users u ON cr.sender_id = u.id
         JOIN user_profiles p ON u.id = p.user_id
         WHERE cr.receiver_id = ? AND cr.status = 'PENDING'
         ORDER BY cr.created_at DESC`,
        [currentUserId]
      );

      // Sent pending requests
      const [sent] = await pool.query(
        `SELECT cr.id as request_id, cr.created_at, cr.status,
                u.id as user_id, u.uuid, u.email,
                p.full_name, p.username, p.profile_image, p.about, p.is_online
         FROM contact_requests cr
         JOIN users u ON cr.receiver_id = u.id
         JOIN user_profiles p ON u.id = p.user_id
         WHERE cr.sender_id = ? AND cr.status = 'PENDING'
         ORDER BY cr.created_at DESC`,
        [currentUserId]
      );

      return res.status(200).json({
        success: true,
        data: {
          incoming,
          sent
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/contacts/requests/:id/accept
  static async acceptContactRequest(req, res, next) {
    const connection = await pool.getConnection();
    try {
      const currentUserId = req.user.userId;
      const requestId = req.params.id;

      await connection.beginTransaction();

      const [reqRows] = await connection.query(
        'SELECT * FROM contact_requests WHERE id = ? AND receiver_id = ? AND status = \'PENDING\'',
        [requestId, currentUserId]
      );

      if (reqRows.length === 0) {
        await connection.rollback();
        return res.status(404).json({ success: false, message: 'Request not found or already processed.' });
      }

      const senderId = reqRows[0].sender_id;

      // Mark request accepted
      await connection.query(
        'UPDATE contact_requests SET status = \'ACCEPTED\', updated_at = NOW() WHERE id = ?',
        [requestId]
      );

      // Add mutual contact relationships
      await connection.query(
        `INSERT IGNORE INTO contacts (user_id, contact_user_id) VALUES (?, ?), (?, ?)`,
        [currentUserId, senderId, senderId, currentUserId]
      );

      await connection.commit();

      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io) {
          io.to(`user_${senderId}`).emit('contact_request_accepted', {
            requestId,
            acceptedBy: currentUserId
          });
          io.to(`user_${currentUserId}`).emit('contact_request_accepted', {
            requestId,
            contactUserId: senderId
          });
        }
      } catch (err) {
        console.error('[Contact Socket Error]', err.message);
      }

      return res.status(200).json({
        success: true,
        message: 'Contact request accepted.'
      });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }

  // POST /api/v1/contacts/requests/:id/reject
  static async rejectContactRequest(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const requestId = req.params.id;

      const [reqRows] = await pool.query(
        'SELECT sender_id FROM contact_requests WHERE id = ? AND receiver_id = ?',
        [requestId, currentUserId]
      );

      await pool.query(
        'UPDATE contact_requests SET status = \'REJECTED\', updated_at = NOW() WHERE id = ? AND receiver_id = ?',
        [requestId, currentUserId]
      );

      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io && reqRows.length > 0) {
          io.to(`user_${reqRows[0].sender_id}`).emit('contact_request_rejected', {
            requestId
          });
          io.to(`user_${currentUserId}`).emit('contact_request_rejected', {
            requestId
          });
        }
      } catch (err) {}

      return res.status(200).json({
        success: true,
        message: 'Contact request rejected.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/contacts/requests/:id (Cancel sent request)
  static async cancelContactRequest(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const requestId = req.params.id;

      const [reqRows] = await pool.query(
        'SELECT receiver_id FROM contact_requests WHERE id = ? AND sender_id = ?',
        [requestId, currentUserId]
      );

      await pool.query(
        'DELETE FROM contact_requests WHERE id = ? AND sender_id = ?',
        [requestId, currentUserId]
      );

      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io && reqRows.length > 0) {
          io.to(`user_${reqRows[0].receiver_id}`).emit('contact_request_cancelled', {
            requestId
          });
          io.to(`user_${currentUserId}`).emit('contact_request_cancelled', {
            requestId
          });
        }
      } catch (err) {}

      return res.status(200).json({
        success: true,
        message: 'Contact request cancelled.'
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = ContactController;
