const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');

function setupChatSocket(io, socket) {
  const userId = socket.user.userId;

  // Join conversation room
  socket.on('conversation:join', (conversationId) => {
    socket.join(`conv_${conversationId}`);
  });

  // Leave conversation room
  socket.on('conversation:leave', (conversationId) => {
    socket.leave(`conv_${conversationId}`);
  });

  // Typing start
  socket.on('typing:start', ({ conversationId, username }) => {
    socket.to(`conv_${conversationId}`).emit('typing:start', {
      conversationId,
      userId,
      username: username || socket.user.email
    });
  });

  // Typing stop
  socket.on('typing:stop', ({ conversationId }) => {
    socket.to(`conv_${conversationId}`).emit('typing:stop', {
      conversationId,
      userId
    });
  });

  // Send real-time message via socket
  socket.on('message:send', async (data, callback) => {
    try {
      const {
        conversationId,
        messageType = 'TEXT',
        messageText,
        mediaId,
        replyToMessageId,
        forwardedFromMessageId,
        latitude,
        longitude,
        locationName,
        contactName,
        contactPhone
      } = data;

      if (!conversationId) {
        if (callback) callback({ success: false, message: 'conversationId is required' });
        return;
      }

      // Check membership
      const [members] = await pool.query(
        'SELECT user_id FROM conversation_members WHERE conversation_id = ? AND left_at IS NULL',
        [conversationId]
      );

      const isMember = members.some(m => m.user_id === userId);
      if (!isMember) {
        if (callback) callback({ success: false, message: 'Forbidden' });
        return;
      }

      // Check if DIRECT and if blocked
      const [convInfo] = await pool.query(
        'SELECT conversation_type, disappearing_duration FROM conversations WHERE id = ?',
        [conversationId]
      );

      if (convInfo.length > 0 && convInfo[0].conversation_type === 'DIRECT') {
        const otherMember = members.find(m => m.user_id !== userId);
        if (otherMember) {
          const [blocked] = await pool.query(
            `SELECT 1 FROM blocked_users 
             WHERE (blocker_id = ? AND blocked_user_id = ?) 
                OR (blocker_id = ? AND blocked_user_id = ?)`,
            [userId, otherMember.user_id, otherMember.user_id, userId]
          );
          if (blocked.length > 0) {
            if (callback) callback({ success: false, message: 'Cannot send messages to a blocked contact.' });
            return;
          }
        }
      }

      // Disappearing expiration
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
      const [insertResult] = await pool.query(
        `INSERT INTO messages 
         (uuid, conversation_id, sender_id, message_type, message_text, media_id, reply_to_message_id, 
          forwarded_from_message_id, latitude, longitude, location_name, contact_name, contact_phone, status, expires_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'SENT', ?)`,
        [
          messageUuid,
          conversationId,
          userId,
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
          expiresAt
        ]
      );

      const messageId = insertResult.insertId;

      // Update conversation timestamp
      await pool.query('UPDATE conversations SET updated_at = NOW() WHERE id = ?', [conversationId]);

      // Fetch complete message payload
      const [msgRows] = await pool.query(
        `SELECT 
          m.id, m.uuid, m.conversation_id, m.sender_id, m.message_type, 
          m.message_text, m.media_id, m.reply_to_message_id, m.forwarded_from_message_id,
          m.latitude, m.longitude, m.location_name, m.contact_name, m.contact_phone,
          m.status, m.is_edited, m.is_deleted, m.deleted_for_all, m.created_at, m.updated_at,
          p.full_name as sender_name, p.username as sender_username, p.profile_image as sender_image,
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

      const msg = msgRows[0];
      const payload = {
        id: msg.id,
        uuid: msg.uuid,
        conversationId: msg.conversation_id,
        senderId: msg.sender_id,
        senderName: msg.sender_name,
        senderUsername: msg.sender_username,
        senderImage: msg.sender_image,
        messageType: msg.message_type,
        messageText: msg.message_text,
        media: msg.media_id ? {
          id: msg.media_id,
          fileName: msg.media_file_name,
          originalName: msg.media_original_name,
          mimeType: msg.media_mime_type,
          fileSize: msg.media_file_size,
          url: msg.media_storage_path,
          duration: msg.media_duration_seconds
        } : null,
        replyTo: msg.reply_to_message_id,
        location: msg.latitude ? { latitude: parseFloat(msg.latitude), longitude: parseFloat(msg.longitude), name: msg.location_name } : null,
        contact: msg.contact_name ? { name: msg.contact_name, phone: msg.contact_phone } : null,
        status: msg.status,
        isEdited: false,
        isDeleted: false,
        reactions: [],
        createdAt: msg.created_at,
        updatedAt: msg.updated_at
      };

      // Broadcast to room
      io.to(`conv_${conversationId}`).emit('message:new', payload);

      // Also broadcast to each member's personal room (for users on Chats list)
      for (const m of members) {
        io.to(`user_${m.user_id}`).emit('message:new', payload);
      }

      if (callback) callback({ success: true, message: payload });
    } catch (err) {
      console.error('[Chat Socket Send Error]', err);
      if (callback) callback({ success: false, message: err.message });
    }
  });

  // Message delivered acknowledgement
  socket.on('message:delivered', async ({ messageId, conversationId }) => {
    try {
      await pool.query(
        "UPDATE messages SET status = 'DELIVERED', delivered_at = NOW(), updated_at = NOW() WHERE id = ? AND status = 'SENT'",
        [messageId]
      );

      const payload = {
        messageId,
        conversationId,
        deliveredTo: userId
      };

      socket.to(`conv_${conversationId}`).emit('message:delivered', payload);

      // Also notify members' personal rooms
      const [members] = await pool.query(
        'SELECT user_id FROM conversation_members WHERE conversation_id = ? AND user_id != ? AND left_at IS NULL',
        [conversationId, userId]
      );
      for (const m of members) {
        io.to(`user_${m.user_id}`).emit('message:delivered', payload);
      }
    } catch (err) {
      console.error('[Delivered status error]', err);
    }
  });

  // Message read acknowledgement
  socket.on('message:read', async ({ conversationId, messageIds = [] }) => {
    try {
      // Find unread messages to mark as read
      const [unreadRows] = await pool.query(
        "SELECT id FROM messages WHERE conversation_id = ? AND sender_id != ? AND status != 'READ'",
        [conversationId, userId]
      );
      const affectedIds = unreadRows.map(r => r.id);

      if (affectedIds.length > 0) {
        await pool.query(
          "UPDATE messages SET status = 'READ', read_at = NOW(), updated_at = NOW() WHERE id IN (?)",
          [affectedIds]
        );
      }

      // Update last read pointer
      const [[maxMsg]] = await pool.query(
        'SELECT MAX(id) as maxId FROM messages WHERE conversation_id = ?',
        [conversationId]
      );

      if (maxMsg && maxMsg.maxId) {
        await pool.query(
          'UPDATE conversation_members SET last_read_message_id = ? WHERE conversation_id = ? AND user_id = ?',
          [maxMsg.maxId, conversationId, userId]
        );
      }

      const finalMessageIds = (Array.isArray(messageIds) && messageIds.length > 0)
        ? messageIds
        : affectedIds;

      const payload = {
        conversationId,
        readBy: userId,
        messageIds: finalMessageIds
      };

      socket.to(`conv_${conversationId}`).emit('message:read', payload);

      // Also notify members' personal rooms (so sender on Chats list updates immediately)
      const [members] = await pool.query(
        'SELECT user_id FROM conversation_members WHERE conversation_id = ? AND user_id != ? AND left_at IS NULL',
        [conversationId, userId]
      );
      for (const m of members) {
        io.to(`user_${m.user_id}`).emit('message:read', payload);
      }
    } catch (err) {
      console.error('[Read status error]', err);
    }
  });

  // Real-time Reaction
  socket.on('reaction:update', ({ messageId, conversationId, reaction, userId: rUserId }) => {
    io.to(`conv_${conversationId}`).emit('reaction:update', {
      messageId,
      conversationId,
      reaction,
      userId: rUserId || userId
    });
  });

  // Real-time Delete
  socket.on('message:delete', ({ messageId, conversationId, deletedForAll }) => {
    io.to(`conv_${conversationId}`).emit('message:delete', {
      messageId,
      conversationId,
      deletedForAll
    });
  });

  // Real-time Edit
  socket.on('message:edit', ({ messageId, conversationId, text }) => {
    io.to(`conv_${conversationId}`).emit('message:edit', {
      messageId,
      conversationId,
      text
    });
  });
}

module.exports = setupChatSocket;
