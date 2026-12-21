const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');
const { CONVERSATION_TYPES } = require('../config/constants');

class ConversationController {
  // GET /api/v1/conversations
  static async getConversations(req, res, next) {
    try {
      const currentUserId = req.user.userId;

      const [conversations] = await pool.query(
        `SELECT 
            c.id, c.uuid, c.name, c.group_image, c.disappearing_duration, c.theme_preference, c.conversation_type, c.created_at, c.updated_at,
            cm.role as my_role, cm.is_muted, cm.muted_until,
            (SELECT COUNT(*) FROM messages m 
             WHERE m.conversation_id = c.id 
               AND m.id > IFNULL(cm.last_read_message_id, 0)
               AND m.sender_id != ?) as unread_count,
            lm.id as last_message_id,
            lm.message_type as last_message_type,
            lm.message_text as last_message_text,
            lm.sender_id as last_message_sender_id,
            lm.status as last_message_status,
            lm.created_at as last_message_time,
            -- Direct contact info if type is DIRECT
            other_user.id as direct_user_id,
            other_user.uuid as direct_user_uuid,
            other_profile.full_name as direct_user_name,
            other_profile.username as direct_user_username,
            other_profile.profile_image as direct_user_image,
            other_profile.is_online as direct_user_online,
            other_profile.last_seen as direct_user_last_seen
         FROM conversation_members cm
         JOIN conversations c ON cm.conversation_id = c.id
         -- Join last message (TiDB-compatible derived table instead of correlated subquery in ON)
         LEFT JOIN (
             SELECT m_max.conversation_id, MAX(m_max.id) as max_id
             FROM messages m_max
             GROUP BY m_max.conversation_id
         ) lm_idx ON lm_idx.conversation_id = c.id
         LEFT JOIN messages lm ON lm.id = lm_idx.max_id
         -- Join other participant for DIRECT conversations
         LEFT JOIN conversation_members other_cm ON (c.id = other_cm.conversation_id AND other_cm.user_id != ? AND c.conversation_type = 'DIRECT')
         LEFT JOIN users other_user ON other_cm.user_id = other_user.id
         LEFT JOIN user_profiles other_profile ON other_user.id = other_profile.user_id
         WHERE cm.user_id = ? AND cm.left_at IS NULL
         ORDER BY IFNULL(lm.created_at, c.created_at) DESC`,
        [currentUserId, currentUserId, currentUserId]
      );

      const formatted = conversations.map(conv => {
        const isGroup = conv.conversation_type === CONVERSATION_TYPES.GROUP;
        const isMutedNow = Boolean(conv.is_muted) && (!conv.muted_until || new Date(conv.muted_until) > new Date());
        return {
          id: conv.id,
          uuid: conv.uuid,
          conversationType: conv.conversation_type,
          name: isGroup ? conv.name : (conv.direct_user_name || 'Chattrix User'),
          image: isGroup ? conv.group_image : conv.direct_user_image,
          myRole: conv.my_role,
          isMuted: isMutedNow,
          mutedUntil: conv.muted_until,
          disappearingDuration: conv.disappearing_duration || 'off',
          themePreference: conv.theme_preference || 'default',
          unreadCount: parseInt(conv.unread_count || 0, 10),
          createdAt: conv.created_at,
          updatedAt: conv.updated_at,
          lastMessage: conv.last_message_id ? {
            id: conv.last_message_id,
            type: conv.last_message_type,
            text: conv.last_message_text,
            senderId: conv.last_message_sender_id,
            status: conv.last_message_status,
            createdAt: conv.last_message_time
          } : null,
          directUser: !isGroup && conv.direct_user_id ? {
            id: conv.direct_user_id,
            uuid: conv.direct_user_uuid,
            fullName: conv.direct_user_name,
            username: conv.direct_user_username,
            profileImage: conv.direct_user_image,
            isOnline: Boolean(conv.direct_user_online),
            lastSeen: conv.direct_user_last_seen
          } : null
        };
      });

      return res.status(200).json({
        success: true,
        data: { conversations: formatted }
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations
  // Create direct or group conversation
  static async createConversation(req, res, next) {
    const connection = await pool.getConnection();
    try {
      const currentUserId = req.user.userId;
      const { type = 'DIRECT', recipientId, memberIds = [], name, groupImage } = req.body;

      await connection.beginTransaction();

      if (type === 'DIRECT') {
        if (!recipientId) {
          await connection.rollback();
          return res.status(400).json({ success: false, message: 'recipientId is required for DIRECT chat.' });
        }

        // Check if direct conversation already exists between these 2 users
        const [existing] = await connection.query(
          `SELECT c.id, c.uuid 
           FROM conversations c
           JOIN conversation_members cm1 ON c.id = cm1.conversation_id AND cm1.user_id = ?
           JOIN conversation_members cm2 ON c.id = cm2.conversation_id AND cm2.user_id = ?
           WHERE c.conversation_type = 'DIRECT' LIMIT 1`,
          [currentUserId, recipientId]
        );

        if (existing.length > 0) {
          await connection.commit();
          return res.status(200).json({
            success: true,
            message: 'Conversation already exists.',
            data: { conversationId: existing[0].id, uuid: existing[0].uuid }
          });
        }

        // Create new direct conversation
        const convUuid = uuidv4();
        const [convResult] = await connection.query(
          'INSERT INTO conversations (uuid, conversation_type, created_by) VALUES (?, ?, ?)',
          [convUuid, 'DIRECT', currentUserId]
        );
        const convId = convResult.insertId;

        // Add both members
        await connection.query(
          'INSERT INTO conversation_members (conversation_id, user_id, role) VALUES (?, ?, ?), (?, ?, ?)',
          [convId, currentUserId, 'MEMBER', convId, recipientId, 'MEMBER']
        );

        await connection.commit();
        return res.status(201).json({
          success: true,
          message: 'Direct conversation created.',
          data: { conversationId: convId, uuid: convUuid }
        });
      } else {
        // GROUP
        if (!name || name.trim().length === 0) {
          await connection.rollback();
          return res.status(400).json({ success: false, message: 'Group name is required.' });
        }

        const convUuid = uuidv4();
        const [convResult] = await connection.query(
          'INSERT INTO conversations (uuid, name, group_image, conversation_type, created_by) VALUES (?, ?, ?, ?, ?)',
          [convUuid, name.trim(), groupImage || null, 'GROUP', currentUserId]
        );
        const convId = convResult.insertId;

        // Add creator as ADMIN
        await connection.query(
          'INSERT INTO conversation_members (conversation_id, user_id, role) VALUES (?, ?, ?)',
          [convId, currentUserId, 'ADMIN']
        );

        // Add other members
        const uniqueMembers = [...new Set(memberIds)].filter(id => id !== currentUserId);
        for (const mId of uniqueMembers) {
          await connection.query(
            'INSERT INTO conversation_members (conversation_id, user_id, role) VALUES (?, ?, ?)',
            [convId, mId, 'MEMBER']
          );
        }

        await connection.commit();
        return res.status(201).json({
          success: true,
          message: 'Group conversation created.',
          data: { conversationId: convId, uuid: convUuid }
        });
      }
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }

  // GET /api/v1/conversations/:id
  static async getConversationById(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = req.params.id;

      const [convRows] = await pool.query(
        `SELECT c.*, cm.role as my_role, cm.is_muted, cm.muted_until 
         FROM conversations c
         JOIN conversation_members cm ON c.id = cm.conversation_id AND cm.user_id = ?
         WHERE c.id = ?`,
        [currentUserId, convId]
      );

      if (convRows.length === 0) {
        return res.status(404).json({ success: false, message: 'Conversation not found or access denied.' });
      }

      const conversation = convRows[0];
      const isMutedNow = Boolean(conversation.is_muted) && (!conversation.muted_until || new Date(conversation.muted_until) > new Date());
      conversation.is_muted = isMutedNow;

      // Get members
      const [members] = await pool.query(
        `SELECT cm.user_id, cm.role, cm.joined_at,
                u.uuid, u.email, p.full_name, p.username, p.profile_image, p.about, p.is_online, p.last_seen
         FROM conversation_members cm
         JOIN users u ON cm.user_id = u.id
         JOIN user_profiles p ON u.id = p.user_id
         WHERE cm.conversation_id = ? AND cm.left_at IS NULL`,
        [convId]
      );

      return res.status(200).json({
        success: true,
        data: {
          conversation: {
            ...conversation,
            members
          }
        }
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations/:id/members
  static async addMembers(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = req.params.id;
      const { userIds } = req.body;

      if (!userIds || !Array.isArray(userIds) || userIds.length === 0) {
        return res.status(400).json({ success: false, message: 'userIds array is required.' });
      }

      // Verify current user is admin in group
      const [roleCheck] = await pool.query(
        'SELECT role FROM conversation_members WHERE conversation_id = ? AND user_id = ?',
        [convId, currentUserId]
      );

      if (roleCheck.length === 0 || roleCheck[0].role !== 'ADMIN') {
        return res.status(403).json({ success: false, message: 'Only group admins can add members.' });
      }

      for (const uid of userIds) {
        await pool.query(
          `INSERT INTO conversation_members (conversation_id, user_id, role, joined_at, left_at)
           VALUES (?, ?, 'MEMBER', NOW(), NULL)
           ON DUPLICATE KEY UPDATE left_at = NULL, role = 'MEMBER'`,
          [convId, uid]
        );
      }

      return res.status(200).json({ success: true, message: 'Members added successfully.' });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // DELETE /api/v1/conversations/:id/members/:userId
  static async removeMember(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = req.params.id;
      const targetUserId = parseInt(req.params.userId, 10);

      // Verify permission (admin removing someone, or user leaving)
      if (currentUserId !== targetUserId) {
        const [roleCheck] = await pool.query(
          'SELECT role FROM conversation_members WHERE conversation_id = ? AND user_id = ?',
          [convId, currentUserId]
        );
        if (roleCheck.length === 0 || roleCheck[0].role !== 'ADMIN') {
          return res.status(403).json({ success: false, message: 'Only admins can remove members.' });
        }
      }

      await pool.query(
        'UPDATE conversation_members SET left_at = NOW() WHERE conversation_id = ? AND user_id = ?',
        [convId, targetUserId]
      );

      return res.status(200).json({ success: true, message: 'Member removed / left group.' });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations/:id/read
  // Marks all unread incoming messages as READ for authenticated user
  static async markConversationAsRead(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = parseInt(req.params.id, 10);

      if (isNaN(convId)) {
        return res.status(400).json({ success: false, message: 'Invalid conversation ID.' });
      }

      // 1. Verify user is an active member of this conversation
      const [memberRows] = await pool.query(
        'SELECT id, last_read_message_id FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [convId, currentUserId]
      );

      if (memberRows.length === 0) {
        return res.status(403).json({ success: false, message: 'Access denied: You are not a member of this conversation.' });
      }

      // 2. Find highest message ID in this conversation
      const [[maxMsgRow]] = await pool.query(
        'SELECT MAX(id) as maxId FROM messages WHERE conversation_id = ?',
        [convId]
      );
      const maxId = maxMsgRow ? maxMsgRow.maxId : null;

      // 3. Find unread incoming messages that will be marked read
      const [unreadRows] = await pool.query(
        `SELECT id FROM messages 
         WHERE conversation_id = ? AND sender_id != ? AND status != 'READ'`,
        [convId, currentUserId]
      );
      const readMessageIds = unreadRows.map(r => r.id);

      // 4. Update messages status to READ
      if (readMessageIds.length > 0) {
        await pool.query(
          `UPDATE messages SET status = 'READ', read_at = NOW(), updated_at = NOW() 
           WHERE id IN (?)`,
          [readMessageIds]
        );
      }

      // 5. Update last_read_message_id in conversation_members
      if (maxId) {
        await pool.query(
          'UPDATE conversation_members SET last_read_message_id = ? WHERE conversation_id = ? AND user_id = ?',
          [maxId, convId, currentUserId]
        );
      }

      // 6. Emit real-time Socket.IO read event to conversation room and all member rooms
      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io) {
          const payload = {
            conversationId: convId,
            readBy: currentUserId,
            messageIds: readMessageIds
          };
          io.to(`conv_${convId}`).emit('message:read', payload);

          // Also broadcast to conversation members' personal rooms so their Chats list updates in real-time
          const [otherMembers] = await pool.query(
            'SELECT user_id FROM conversation_members WHERE conversation_id = ? AND user_id != ? AND left_at IS NULL',
            [convId, currentUserId]
          );
          for (const m of otherMembers) {
            io.to(`user_${m.user_id}`).emit('message:read', payload);
          }
        }
      } catch (socketErr) {
        console.error('[markConversationAsRead Socket Error]', socketErr);
      }

      return res.status(200).json({
        success: true,
        message: 'Conversation marked as read.',
        data: {
          conversationId: convId,
          unreadCount: 0,
          markedCount: readMessageIds.length
        }
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations/:id/mute
  static async muteConversation(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = parseInt(req.params.id, 10);
      const { mute, duration } = req.body; // duration: '8h', '1w', 'always', or null to unmute

      if (isNaN(convId)) {
        return res.status(400).json({ success: false, message: 'Invalid conversation ID.' });
      }

      let isMuted = mute === true || mute === 1 || mute === 'true';
      let mutedUntil = null;

      if (isMuted) {
        const now = new Date();
        if (duration === '8h') {
          mutedUntil = new Date(now.getTime() + 8 * 60 * 60 * 1000);
        } else if (duration === '1w') {
          mutedUntil = new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000);
        } else {
          // 'always' or indefinite
          mutedUntil = null;
        }
      }

      await pool.query(
        'UPDATE conversation_members SET is_muted = ?, muted_until = ? WHERE conversation_id = ? AND user_id = ?',
        [isMuted ? 1 : 0, mutedUntil, convId, currentUserId]
      );

      return res.status(200).json({
        success: true,
        message: isMuted ? 'Conversation muted.' : 'Conversation unmuted.',
        data: { conversationId: convId, isMuted, mutedUntil }
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations/:id/disappearing
  static async setDisappearingMessages(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = parseInt(req.params.id, 10);
      const { duration = 'off' } = req.body; // 'off', '24h', '7d', '90d'

      // Check membership
      const [memberRows] = await pool.query(
        'SELECT role FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [convId, currentUserId]
      );

      if (memberRows.length === 0) {
        return res.status(403).json({ success: false, message: 'Access denied.' });
      }

      await pool.query(
        'UPDATE conversations SET disappearing_duration = ? WHERE id = ?',
        [duration, convId]
      );

      // Broadcast update via socket
      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io) {
          io.to(`conv_${convId}`).emit('conversation:disappearing_updated', {
            conversationId: convId,
            disappearingDuration: duration,
            updatedBy: currentUserId
          });
        }
      } catch (e) {
        console.error('Socket error notifying disappearing update', e);
      }

      return res.status(200).json({
        success: true,
        message: 'Disappearing messages duration updated.',
        data: { conversationId: convId, disappearingDuration: duration }
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations/:id/theme
  static async setChatTheme(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = parseInt(req.params.id, 10);
      const { theme = 'default' } = req.body; // 'default', 'light', 'dark', 'wallpaper:...'

      const [memberRows] = await pool.query(
        'SELECT id FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [convId, currentUserId]
      );

      if (memberRows.length === 0) {
        return res.status(403).json({ success: false, message: 'Access denied.' });
      }

      await pool.query(
        'UPDATE conversations SET theme_preference = ? WHERE id = ?',
        [theme, convId]
      );

      return res.status(200).json({
        success: true,
        message: 'Chat theme updated.',
        data: { conversationId: convId, theme }
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // POST /api/v1/conversations/:id/clear
  static async clearChat(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const convId = parseInt(req.params.id, 10);

      // Verify membership
      const [memberRows] = await pool.query(
        'SELECT id FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [convId, currentUserId]
      );

      if (memberRows.length === 0) {
        return res.status(403).json({ success: false, message: 'Access denied.' });
      }

      // Mark all current messages in this conversation as deleted for this user
      const [messages] = await pool.query(
        'SELECT id FROM messages WHERE conversation_id = ?',
        [convId]
      );

      if (messages.length > 0) {
        const values = messages.map(m => [m.id, currentUserId]);
        await pool.query(
          'INSERT IGNORE INTO message_deleted_for_users (message_id, user_id) VALUES ?',
          [values]
        );
      }

      return res.status(200).json({
        success: true,
        message: 'Chat cleared for you.'
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }

  // DELETE /api/v1/conversations/:id
  static async deleteConversation(req, res, next) {
    try {
      const conversationId = req.params.id;
      const currentUserId = req.user.userId;

      const [membership] = await pool.query(
        'SELECT id FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [conversationId, currentUserId]
      );

      if (membership.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Conversation not found.'
        });
      }

      // Permanently remove this user's membership so the conversation is never shown again and cannot be retrieved
      await pool.query(
        'DELETE FROM conversation_members WHERE conversation_id = ? AND user_id = ?',
        [conversationId, currentUserId]
      );

      // If no members remain, delete the conversation record as well
      const [remaining] = await pool.query(
        'SELECT COUNT(*) as count FROM conversation_members WHERE conversation_id = ?',
        [conversationId]
      );
      if (remaining[0].count === 0) {
        await pool.query('DELETE FROM conversations WHERE id = ?', [conversationId]);
      }

      return res.status(200).json({
        success: true,
        message: 'Conversation deleted permanently.'
      });
    } catch (error) {
      console.error('[GET CONVERSATIONS ERROR]', error.code, error.message);
      next(error);
    }
  }
}

module.exports = ConversationController;

