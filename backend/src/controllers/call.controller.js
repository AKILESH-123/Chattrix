const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');
const { CALL_TYPES, CALL_STATUS } = require('../config/constants');

class CallController {
  // GET /api/v1/calls/ice-servers
  static async getIceServers(req, res, next) {
    try {
      const stunServers = (process.env.WEBRTC_STUN_SERVER || 'stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302')
        .split(',')
        .map(s => s.trim())
        .filter(Boolean);

      const iceServers = [
        {
          urls: stunServers
        }
      ];

      if (process.env.WEBRTC_TURN_SERVER) {
        const turnUrls = process.env.WEBRTC_TURN_SERVER
          .split(',')
          .map(s => s.trim())
          .filter(Boolean);

        iceServers.push({
          urls: turnUrls,
          username: process.env.WEBRTC_TURN_USERNAME || '',
          credential: process.env.WEBRTC_TURN_PASSWORD || ''
        });
      }

      return res.status(200).json({
        success: true,
        data: { iceServers }
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/calls (Call History)
  static async getCallHistory(req, res, next) {
    try {
      const currentUserId = req.user.userId;

      const [calls] = await pool.query(
        `SELECT 
            c.id, c.uuid, c.call_type, c.status, c.started_at, c.answered_at, c.ended_at, c.duration, c.end_reason, c.created_at,
            c.caller_id,
            caller_u.email as caller_email,
            caller_p.full_name as caller_name,
            caller_p.username as caller_username,
            caller_p.profile_image as caller_image,
            other_u.id as other_user_id,
            other_u.email as other_email,
            other_p.full_name as other_name,
            other_p.username as other_username,
            other_p.profile_image as other_image,
            CASE 
              WHEN c.caller_id = ? THEN 'OUTGOING'
              ELSE 'INCOMING'
            END as direction
         FROM calls c
         JOIN call_participants cp ON c.id = cp.call_id
         JOIN users caller_u ON c.caller_id = caller_u.id
         JOIN user_profiles caller_p ON c.caller_id = caller_p.user_id
         LEFT JOIN call_participants other_cp ON (c.id = other_cp.call_id AND other_cp.user_id != ?)
         LEFT JOIN users other_u ON other_cp.user_id = other_u.id
         LEFT JOIN user_profiles other_p ON other_cp.user_id = other_p.user_id
         WHERE cp.user_id = ?
         ORDER BY c.started_at DESC
         LIMIT 60`,
        [currentUserId, currentUserId, currentUserId]
      );

      return res.status(200).json({
        success: true,
        data: { calls }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/calls (Initiate call)
  static async initiateCall(req, res, next) {
    const connection = await pool.getConnection();
    try {
      const callerId = req.user.userId;
      const { receiverId, callType = CALL_TYPES.VOICE } = req.body;

      if (!receiverId) {
        return res.status(400).json({ success: false, message: 'receiverId is required.' });
      }

      if (parseInt(receiverId, 10) === parseInt(callerId, 10)) {
        return res.status(400).json({ success: false, message: 'Cannot call yourself.' });
      }

      // Check target user existence and status
      const [targetUsers] = await connection.query(
        'SELECT id, email, account_status FROM users WHERE id = ?',
        [receiverId]
      );
      if (targetUsers.length === 0 || targetUsers[0].account_status !== 'ACTIVE') {
        return res.status(404).json({ success: false, message: 'Target user not found or unavailable.' });
      }

      // Check blocked status in both directions
      const [blocked] = await connection.query(
        `SELECT blocker_id FROM blocked_users 
         WHERE (blocker_id = ? AND blocked_user_id = ?) 
            OR (blocker_id = ? AND blocked_user_id = ?)`,
        [callerId, receiverId, receiverId, callerId]
      );
      if (blocked.length > 0) {
        const isBlockedByOther = blocked.some(b => b.blocker_id === parseInt(receiverId, 10));
        return res.status(403).json({
          success: false,
          code: 'USER_BLOCKED',
          message: isBlockedByOther
            ? 'Cannot place call: You are blocked by this user.'
            : 'Cannot place call: You have blocked this user.'
        });
      }

      // Auto-cleanup stale calls stuck in active states so users never get permanently blocked with 409 USER_BUSY
      await connection.query(
        `UPDATE calls
         SET status = CASE WHEN status IN ('CALLING', 'RINGING') THEN 'MISSED' ELSE 'ENDED' END,
             ended_at = NOW(),
             end_reason = 'stale_cleanup'
         WHERE (status IN ('CALLING', 'RINGING') AND started_at < DATE_SUB(NOW(), INTERVAL 2 MINUTE))
            OR (status IN ('ACCEPTED', 'CONNECTED') AND started_at < DATE_SUB(NOW(), INTERVAL 2 HOUR))`
      );

      // Check if receiver is genuinely busy in an active recent call
      const [busyRows] = await connection.query(
        `SELECT c.id FROM calls c
         JOIN call_participants cp ON c.id = cp.call_id
         WHERE cp.user_id = ? AND c.status IN ('CALLING', 'RINGING', 'ACCEPTED', 'CONNECTED')
         LIMIT 1`,
        [receiverId]
      );
      if (busyRows.length > 0) {
        return res.status(409).json({
          success: false,
          code: 'USER_BUSY',
          message: 'Target user is currently in another call.'
        });
      }

      await connection.beginTransaction();

      const callUuid = uuidv4();
      const [callResult] = await connection.query(
        `INSERT INTO calls (uuid, caller_id, call_type, status, started_at)
         VALUES (?, ?, ?, 'CALLING', NOW())`,
        [callUuid, callerId, callType]
      );

      const callId = callResult.insertId;

      // Add caller participant
      await connection.query(
        `INSERT INTO call_participants (call_id, user_id, status, joined_at)
         VALUES (?, ?, 'ACCEPTED', NOW())`,
        [callId, callerId]
      );

      // Add receiver participant
      await connection.query(
        `INSERT INTO call_participants (call_id, user_id, status)
         VALUES (?, ?, 'RINGING')`,
        [callId, receiverId]
      );

      await connection.commit();

      return res.status(201).json({
        success: true,
        message: 'Call initiated.',
        data: {
          callId,
          uuid: callUuid,
          callType,
          status: 'CALLING'
        }
      });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }

  // PUT /api/v1/calls/:id (Update status: ACCEPTED, CONNECTED, ENDED, REJECTED, MISSED, BUSY, CANCELLED, TIMEOUT)
  static async updateCallStatus(req, res, next) {
    try {
      const callId = req.params.id;
      const { status, duration, endReason } = req.body;

      if (!status) {
        return res.status(400).json({ success: false, message: 'Status is required.' });
      }

      const validStatus = status.toUpperCase();

      let updateQuery = 'UPDATE calls SET status = ?';
      const params = [validStatus];

      if (validStatus === 'ACCEPTED' || validStatus === 'CONNECTED') {
        updateQuery += ', answered_at = IFNULL(answered_at, NOW())';
      } else if (['ENDED', 'REJECTED', 'MISSED', 'BUSY', 'CANCELLED', 'TIMEOUT', 'FAILED'].includes(validStatus)) {
        updateQuery += ', ended_at = IFNULL(ended_at, NOW())';
        if (duration !== undefined) {
          updateQuery += ', duration = ?';
          params.push(duration);
        }
        if (endReason) {
          updateQuery += ', end_reason = ?';
          params.push(endReason);
        }
      }

      updateQuery += ' WHERE id = ? OR uuid = ?';
      params.push(callId, callId);

      await pool.query(updateQuery, params);

      // Update call participants left_at / status accordingly
      if (['ENDED', 'REJECTED', 'MISSED', 'BUSY', 'CANCELLED', 'TIMEOUT', 'FAILED'].includes(validStatus)) {
        await pool.query(
          `UPDATE call_participants cp
           JOIN calls c ON c.id = cp.call_id
           SET cp.left_at = IFNULL(cp.left_at, NOW())
           WHERE c.id = ? OR c.uuid = ?`,
          [callId, callId]
        );
      }

      return res.status(200).json({
        success: true,
        message: 'Call status updated.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/calls/:id (Delete single call from user history)
  static async deleteCall(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const callId = req.params.id;

      await pool.query(
        `DELETE cp FROM call_participants cp
         JOIN calls c ON c.id = cp.call_id
         WHERE (c.id = ? OR c.uuid = ?) AND cp.user_id = ?`,
        [callId, callId, currentUserId]
      );

      return res.status(200).json({
        success: true,
        message: 'Call removed from history.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/calls (Clear all call history for user)
  static async clearCallHistory(req, res, next) {
    try {
      const currentUserId = req.user.userId;

      await pool.query(
        'DELETE FROM call_participants WHERE user_id = ?',
        [currentUserId]
      );

      return res.status(200).json({
        success: true,
        message: 'Call history cleared.'
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = CallController;
