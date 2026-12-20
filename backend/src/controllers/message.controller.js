const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');
const { MESSAGE_TYPES, MESSAGE_STATUS } = require('../config/constants');

class MessageController {
  // GET /api/v1/messages/:conversationId
  static async getMessages(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const conversationId = req.params.conversationId;
      const limit = parseInt(req.query.limit || '50', 10);
      const beforeId = req.query.beforeId ? parseInt(req.query.beforeId, 10) : null;

      // Check membership
      const [memberRows] = await pool.query(
        'SELECT id FROM conversation_members WHERE conversation_id = ? AND user_id = ? AND left_at IS NULL',
        [conversationId, currentUserId]
      );

      if (memberRows.length === 0) {
        return res.status(403).json({ success: false, message: 'Access denied to this conversation.' });
      }

      let query = `
        SELECT 
          m.id, m.uuid, m.conversation_id, m.sender_id, m.message_type, 
          m.message_text, m.media_id, m.reply_to_message_id, m.forwarded_from_message_id,
          m.latitude, m.longitude, m.location_name, m.contact_name, m.contact_phone,
          m.status, m.is_edited, m.is_deleted, m.deleted_for_all, m.created_at, m.updated_at,
          -- Sender Profile
          p.full_name as sender_name, p.username as sender_username, p.profile_image as sender_image,
          -- Media info
          mf.file_name as media_file_name, mf.original_name as media_original_name, 
          mf.mime_type as media_mime_type, mf.file_size as media_file_size,
          mf.storage_path as media_storage_path, mf.thumbnail_path as media_thumbnail_path,
          mf.duration_seconds as media_duration_seconds,
          -- Reply info
          rm.message_text as reply_message_text, rm.message_type as reply_message_type,
          rp.full_name as reply_sender_name,
          -- Reactions
          (SELECT JSON_ARRAYAGG(JSON_OBJECT('reaction', mr.reaction, 'userId', mr.user_id))
           FROM message_reactions mr WHERE mr.message_id = m.id) as reactions
        FROM messages m
        JOIN users u ON m.sender_id = u.id
        JOIN user_profiles p ON u.id = p.user_id
        LEFT JOIN media_files mf ON m.media_id = mf.id
        LEFT JOIN messages rm ON m.reply_to_message_id = rm.id
        LEFT JOIN users ru ON rm.sender_id = ru.id
        LEFT JOIN user_profiles rp ON ru.id = rp.user_id
        LEFT JOIN message_deleted_for_users mdfu ON (m.id = mdfu.message_id AND mdfu.user_id = ?)
        WHERE m.conversation_id = ?
          AND mdfu.id IS NULL
          AND (m.expires_at IS NULL OR m.expires_at > NOW())
      `;

      const params = [currentUserId, conversationId];

      if (beforeId) {
        query += ' AND m.id < ?';
        params.push(beforeId);
      }

      query += ' ORDER BY m.created_at DESC LIMIT ?';
      params.push(limit);

      const [messages] = await pool.query(query, params);

      // Mark messages as READ for this user
      if (messages.length > 0) {
        const highestMsgId = messages[0].id;
        await pool.query(
          'UPDATE conversation_members SET last_read_message_id = ? WHERE conversation_id = ? AND user_id = ?',
          [highestMsgId, conversationId, currentUserId]
        );

        // Update read status
        const [updateResult] = await pool.query(
          `UPDATE messages SET status = 'READ' 
           WHERE conversation_id = ? AND sender_id != ? AND status != 'READ'`,
          [conversationId, currentUserId]
        );

        // Broadcast read receipt via Socket.IO if any messages were updated
        try {
          const { getIO } = require('../sockets');
          const io = getIO();
          if (io) {
            const readPayload = {
              conversationId: parseInt(conversationId, 10),
              readBy: currentUserId,
              messageIds: messages.filter(m => m.sender_id !== currentUserId).map(m => m.id)
            };
            io.to(`conv_${conversationId}`).emit('message:read', readPayload);

            // Also broadcast to other conversation members' personal rooms so Chats list updates immediately
            const [otherMembers] = await pool.query(
              'SELECT user_id FROM conversation_members WHERE conversation_id = ? AND user_id != ? AND left_at IS NULL',
              [conversationId, currentUserId]
            );
            for (const m of otherMembers) {
              io.to(`user_${m.user_id}`).emit('message:read', readPayload);
            }
          }
        } catch (socketErr) {
          console.error('[getMessages Socket Read Error]', socketErr);
        }
      }

      // Format response (reverse to ascending order)
      const formatted = messages.reverse().map(msg => ({
        id: msg.id,
        uuid: msg.uuid,
        conversationId: msg.conversation_id,
        senderId: msg.sender_id,
        senderName: msg.sender_name,
        senderUsername: msg.sender_username,
        senderImage: msg.sender_image,
        messageType: msg.message_type,
        messageText: msg.deleted_for_all ? 'This message was deleted' : msg.message_text,
        media: msg.media_id ? {
          id: msg.media_id,
          fileName: msg.media_file_name,
          originalName: msg.media_original_name,
          mimeType: msg.media_mime_type,
          fileSize: msg.media_file_size,
          url: msg.media_storage_path,
          thumbnailUrl: msg.media_thumbnail_path,
          duration: msg.media_duration_seconds
        } : null,
        replyTo: msg.reply_to_message_id ? {
          id: msg.reply_to_message_id,
          text: msg.reply_message_text,
          type: msg.reply_message_type,
          senderName: msg.reply_sender_name
        } : null,
        location: msg.latitude ? {
          latitude: parseFloat(msg.latitude),
          longitude: parseFloat(msg.longitude),
          name: msg.location_name
        } : null,
        contact: msg.contact_name ? {
          name: msg.contact_name,
          phone: msg.contact_phone
        } : null,
        status: msg.status,
        isEdited: Boolean(msg.is_edited),
        isDeleted: Boolean(msg.is_deleted || msg.deleted_for_all),
        reactions: typeof msg.reactions === 'string' ? JSON.parse(msg.reactions) : (msg.reactions || []),
        createdAt: msg.created_at,
        updatedAt: msg.updated_at
      }));

      return res.status(200).json({
        success: true,
        data: { messages: formatted }
      });
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/messages
  static async sendMessage(req, res, next) {
    try {
      const senderId = req.user.userId;
      const {
        conversationId,
        messageType = MESSAGE_TYPES.TEXT,
        messageText,
        mediaId,
        replyToMessageId,
        forwardedFromMessageId,
        latitude,
        longitude,
        locationName,
        contactName,
        contactPhone
      } = req.body;

      if (!conversationId) {
        return res.status(400).json({ success: false, message: 'conversationId is required.' });
      }

      // Check membership
      const [allMembers] = await pool.query(
        'SELECT user_id FROM conversation_members WHERE conversation_id = ? AND left_at IS NULL',
        [conversationId]
      );

      const isMember = allMembers.some(m => m.user_id === senderId);
      if (!isMember) {
        return res.status(403).json({ success: false, message: 'You are not a member of this conversation.' });
      }

      // Check if this is a DIRECT conversation and if either party has blocked the other
      const [convInfo] = await pool.query(
        'SELECT conversation_type, disappearing_duration FROM conversations WHERE id = ?',
        [conversationId]
      );

      if (convInfo.length > 0 && convInfo[0].conversation_type === 'DIRECT') {
        const otherMember = allMembers.find(m => m.user_id !== senderId);
        if (otherMember) {
          const [blocked] = await pool.query(
            `SELECT 1 FROM blocked_users 
             WHERE (blocker_id = ? AND blocked_user_id = ?) 
                OR (blocker_id = ? AND blocked_user_id = ?)`,
            [senderId, otherMember.user_id, otherMember.user_id, senderId]
          );
          if (blocked.length > 0) {
            return res.status(403).json({
              success: false,
              code: 'USER_BLOCKED',
              message: 'Cannot send messages to a blocked contact or user who blocked you.'
            });
          }
        }
      }

      // Calculate expires_at if disappearing messages is enabled
      let expiresAt = null;
      const disappearingDuration = convInfo.length > 0 ? convInfo[0].disappearing_duration : 'off';
      if (disappearingDuration && disappearingDuration !== 'off') {
        const now = new Date();
        if (disappearingDuration === '24h') {
          expiresAt = new Date(now.getTime() + 24 * 60 * 60 * 1000);
        } else if (disappearingDuration === '7d') {
          expiresAt = new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000);
        } else if (disappearingDuration === '90d') {
          expiresAt = new Date(now.getTime() + 90 * 24 * 60 * 60 * 1000);
        }
      }

      const messageUuid = uuidv4();

      const [result] = await pool.query(
        `INSERT INTO messages 
         (uuid, conversation_id, sender_id, message_type, message_text, media_id, reply_to_message_id, 
          forwarded_from_message_id, latitude, longitude, location_name, contact_name, contact_phone, status, expires_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          messageUuid,
          conversationId,
          senderId,
          messageType,
          messageText ? messageText.trim() : null,
          mediaId || null,
          replyToMessageId || null,
          forwardedFromMessageId || null,
          latitude || null,
          longitude || null,
          locationName || null,
          contactName || null,
          contactPhone || null,
          MESSAGE_STATUS.SENT,
          expiresAt
        ]
      );

      const messageId = result.insertId;

      // Update conversation timestamp
      await pool.query('UPDATE conversations SET updated_at = NOW() WHERE id = ?', [conversationId]);

      // Fetch inserted message with joins
      const [rows] = await pool.query(
        `SELECT m.*, p.full_name as sender_name, p.username as sender_username, p.profile_image as sender_image,
                mf.file_name as media_file_name, mf.original_name as media_original_name,
                mf.mime_type as media_mime_type, mf.file_size as media_file_size,
                mf.storage_path as media_storage_path, mf.duration_seconds as media_duration_seconds
         FROM messages m
         JOIN users u ON m.sender_id = u.id
         JOIN user_profiles p ON u.id = p.user_id
         LEFT JOIN media_files mf ON m.media_id = mf.id
         WHERE m.id = ?`,
        [messageId]
      );
      const messageData = rows[0];

      // Broadcast message:new via Socket.IO
      try {
        const { getIO } = require('../sockets');
        const io = getIO();
        if (io) {
          const payload = {
            id: messageData.id,
            uuid: messageData.uuid,
            conversationId: messageData.conversation_id,
            senderId: messageData.sender_id,
            senderName: messageData.sender_name,
            senderUsername: messageData.sender_username,
            senderImage: messageData.sender_image,
            messageType: messageData.message_type,
            messageText: messageData.message_text,
            media: messageData.media_id ? {
              id: messageData.media_id,
              fileName: messageData.media_file_name,
              originalName: messageData.media_original_name,
              mimeType: messageData.media_mime_type,
              fileSize: messageData.media_file_size,
              url: messageData.media_storage_path,
              duration: messageData.media_duration_seconds
            } : null,
            replyTo: messageData.reply_to_message_id,
            location: messageData.latitude ? { latitude: parseFloat(messageData.latitude), longitude: parseFloat(messageData.longitude), name: messageData.location_name } : null,
            contact: messageData.contact_name ? { name: messageData.contact_name, phone: messageData.contact_phone } : null,
            status: messageData.status,
            isEdited: false,
            isDeleted: false,
            reactions: [],
            createdAt: messageData.created_at,
            updatedAt: messageData.updated_at
          };

          io.to(`conv_${conversationId}`).emit('message:new', payload);
          for (const m of allMembers) {
            io.to(`user_${m.user_id}`).emit('message:new', payload);
          }
        }
      } catch (socketErr) {
        console.error('[sendMessage Socket Error]', socketErr);
      }

      return res.status(201).json({
        success: true,
        message: 'Message sent.',
        data: { message: messageData }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/messages/:id (Edit)
  static async editMessage(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const messageId = req.params.id;
      const { text } = req.body;

      if (!text || text.trim().length === 0) {
        return res.status(400).json({ success: false, message: 'Message text cannot be empty.' });
      }

      const [rows] = await pool.query('SELECT * FROM messages WHERE id = ?', [messageId]);
      if (rows.length === 0) {
        return res.status(404).json({ success: false, message: 'Message not found.' });
      }

      const msg = rows[0];
      if (msg.sender_id !== currentUserId) {
        return res.status(403).json({ success: false, message: 'You can only edit your own messages.' });
      }

      if (msg.message_type !== 'TEXT') {
        return res.status(400).json({ success: false, message: 'Only text messages can be edited.' });
      }

      await pool.query(
        'UPDATE messages SET message_text = ?, is_edited = TRUE, updated_at = NOW() WHERE id = ?',
        [text.trim(), messageId]
      );

      return res.status(200).json({
        success: true,
        message: 'Message edited successfully.',
        data: { messageId, messageText: text.trim(), isEdited: true }
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/messages/:id
  static async deleteMessage(req, res, next) {
    try {
      const currentUserId = req.user.userId;
      const messageId = req.params.id;
      const { deleteType = 'for_everyone' } = req.body; // 'for_me' or 'for_everyone'

      const [rows] = await pool.query('SELECT * FROM messages WHERE id = ?', [messageId]);
      if (rows.length === 0) {
        return res.status(404).json({ success: false, message: 'Message not found.' });
      }

      const msg = rows[0];

      if (deleteType === 'for_everyone') {
        if (msg.sender_id !== currentUserId) {
          return res.status(403).json({ success: false, message: 'You can only delete your own message for everyone.' });
        }

        await pool.query(
          'UPDATE messages SET deleted_for_all = TRUE, is_deleted = TRUE WHERE id = ?',
          [messageId]
        );

        return res.status(200).json({
          success: true,
          message: 'Message deleted for everyone.',
          data: { messageId, deletedForAll: true }
        });
      } else {
        // Delete for me
        await pool.query(
          'INSERT INTO message_deleted_for_users (message_id, user_id) VALUES (?, ?) ON DUPLICATE KEY UPDATE deleted_at = NOW()',
          [messageId, currentUserId]
        );

        return res.status(200).json({
          success: true,
          message: 'Message deleted for you.',
          data: { messageId, deletedForMe: true }
        });
      }
    } catch (error) {
      next(error);
    }
  }

  // POST /api/v1/messages/:id/reactions
  static async reactToMessage(req, res, next) {
    try {
      const userId = req.user.userId;
      const messageId = req.params.id;
      const { reaction } = req.body; // e.g. '❤️', '👍', or null to remove

      if (!reaction) {
        // Remove reaction
        await pool.query(
          'DELETE FROM message_reactions WHERE message_id = ? AND user_id = ?',
          [messageId, userId]
        );
        return res.status(200).json({ success: true, message: 'Reaction removed.' });
      }

      await pool.query(
        `INSERT INTO message_reactions (message_id, user_id, reaction)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE reaction = VALUES(reaction), updated_at = NOW()`,
        [messageId, userId, reaction]
      );

      return res.status(200).json({
        success: true,
        message: 'Reaction recorded.',
        data: { messageId, userId, reaction }
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = MessageController;
