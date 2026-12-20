const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');

/**
 * Inserts a CALL type message into the direct conversation between two users
 * and broadcasts it to both parties in real time.
 */
async function recordCallMessageInConversation(io, { callerId, receiverId, callType, status, duration = 0 }) {
  try {
    // 1. Find or create DIRECT conversation between callerId and receiverId
    const [convRows] = await pool.query(
      `SELECT c.id FROM conversations c
       JOIN conversation_members cm1 ON c.id = cm1.conversation_id AND cm1.user_id = ?
       JOIN conversation_members cm2 ON c.id = cm2.conversation_id AND cm2.user_id = ?
       WHERE c.conversation_type = 'DIRECT' LIMIT 1`,
      [callerId, receiverId]
    );

    let conversationId;
    if (convRows.length > 0) {
      conversationId = convRows[0].id;
    } else {
      const convUuid = uuidv4();
      const [newConv] = await pool.query(
        'INSERT INTO conversations (uuid, conversation_type, created_by) VALUES (?, ?, ?)',
        [convUuid, 'DIRECT', callerId]
      );
      conversationId = newConv.insertId;
      await pool.query(
        'INSERT INTO conversation_members (conversation_id, user_id, role) VALUES (?, ?, ?), (?, ?, ?)',
        [conversationId, callerId, 'MEMBER', conversationId, receiverId, 'MEMBER']
      );
    }

    // 2. Format call event summary text
    const isVideo = (callType || '').toUpperCase() === 'VIDEO';
    const isMissed = status === 'MISSED' || status === 'TIMEOUT';
    const isDeclined = status === 'REJECTED' || status === 'DECLINED' || status === 'BUSY';

    let summaryText = '';
    const mins = Math.floor(duration / 60).toString().padLeft ? Math.floor(duration / 60).toString().padStart(2, '0') : String(Math.floor(duration / 60));
    const secs = (duration % 60).toString().padStart ? (duration % 60).toString().padStart(2, '0') : String(duration % 60);
    const durationStr = `${mins}:${secs}`;

    if (isMissed) {
      summaryText = isVideo ? 'Missed video call' : 'Missed audio call';
    } else if (isDeclined) {
      summaryText = isVideo ? 'Declined video call' : 'Declined audio call';
    } else if (duration > 0) {
      summaryText = isVideo ? `Video call (${durationStr})` : `Audio call (${durationStr})`;
    } else {
      summaryText = isVideo ? 'Video call' : 'Audio call';
    }

    const messageUuid = uuidv4();
    const [msgResult] = await pool.query(
      `INSERT INTO messages 
       (uuid, conversation_id, sender_id, message_type, message_text, status)
       VALUES (?, ?, ?, 'CALL', ?, 'SENT')`,
      [messageUuid, conversationId, callerId, summaryText]
    );

    const messageId = msgResult.insertId;
    await pool.query('UPDATE conversations SET updated_at = NOW() WHERE id = ?', [conversationId]);

    // 3. Fetch sender profile to broadcast formatted message
    const [senderProfile] = await pool.query(
      `SELECT p.full_name, p.username, p.profile_image 
       FROM user_profiles p WHERE p.user_id = ?`,
      [callerId]
    );

    const sender = senderProfile[0] || {};
    const messagePayload = {
      id: messageId,
      uuid: messageUuid,
      conversationId,
      senderId: callerId,
      senderName: sender.full_name || 'User',
      senderUsername: sender.username,
      senderImage: sender.profile_image,
      messageType: 'CALL',
      messageText: summaryText,
      media: null,
      replyTo: null,
      location: null,
      contact: null,
      reactions: [],
      status: 'SENT',
      createdAt: new Date().toISOString()
    };

    // Broadcast to the conversation room and personal rooms
    io.to(`conv_${conversationId}`).emit('message:new', messagePayload);
    io.to(`user_${callerId}`).emit('message:new', messagePayload);
    io.to(`user_${receiverId}`).emit('message:new', messagePayload);
  } catch (err) {
    console.error('[CallSocket] Error creating call message in chat:', err.message);
  }
}

function setupCallSocket(io, socket) {
  const userId = socket.user.userId;

  // Join personal call and user rooms
  socket.join(`user_call_${userId}`);
  socket.join(`user_${userId}`);

  // 1. INITIATE CALL
  socket.on('call:initiate', async ({ receiverId, callType = 'VOICE', callId, sdpOffer, callerInfo }) => {
    try {
      const targetUserId = parseInt(receiverId, 10);
      if (!targetUserId || targetUserId === userId) {
        socket.emit('call:error', { callId, message: 'Invalid receiver ID.' });
        return;
      }

      // Check if target is blocked
      const [blocked] = await pool.query(
        `SELECT blocker_id FROM blocked_users 
         WHERE (blocker_id = ? AND blocked_user_id = ?) 
            OR (blocker_id = ? AND blocked_user_id = ?)`,
        [userId, targetUserId, targetUserId, userId]
      );
      if (blocked.length > 0) {
        socket.emit('call:blocked', {
          callId,
          message: 'Cannot place call due to block settings.'
        });
        return;
      }

      // Check if target is busy in another active call
      const [busy] = await pool.query(
        `SELECT c.id FROM calls c
         JOIN call_participants cp ON c.id = cp.call_id
         WHERE cp.user_id = ? AND c.status IN ('CALLING', 'RINGING', 'ACCEPTED', 'CONNECTED')
         LIMIT 1`,
        [targetUserId]
      );
      if (busy.length > 0) {
        socket.emit('call:busy', {
          callId,
          targetUserId,
          message: 'User is currently on another call.'
        });
        return;
      }

      // Send incoming call notification to receiver
      io.to(`user_call_${targetUserId}`).emit('call:incoming', {
        callId,
        callerId: userId,
        callerInfo: {
          id: userId,
          fullName: socket.user.fullName || callerInfo?.fullName || 'Chattrix User',
          email: socket.user.email || callerInfo?.email,
          username: socket.user.username || callerInfo?.username,
          profileImage: callerInfo?.profileImage || null
        },
        callType: (callType || 'VOICE').toUpperCase(),
        sdpOffer,
        timestamp: Date.now()
      });

      // Update call table state to RINGING
      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'RINGING' WHERE (id = ? OR uuid = ?) AND status = 'CALLING'",
          [callId, callId]
        );
      }
    } catch (err) {
      console.error('[call:initiate error]', err);
      socket.emit('call:error', { callId, message: err.message });
    }
  });

  // 2. CALL ACCEPTED
  socket.on('call:accept', async ({ callId, callerId, sdpAnswer }) => {
    try {
      const callerUserId = parseInt(callerId, 10);
      io.to(`user_call_${callerUserId}`).emit('call:answered', {
        callId,
        responderId: userId,
        sdpAnswer,
        timestamp: Date.now()
      });

      // Update database status to CONNECTED
      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'CONNECTED', answered_at = NOW() WHERE id = ? OR uuid = ?",
          [callId, callId]
        );
        await pool.query(
          "UPDATE call_participants SET status = 'ACCEPTED', joined_at = NOW() WHERE (call_id = ? OR call_id = (SELECT id FROM calls WHERE uuid = ?)) AND user_id = ?",
          [callId, callId, userId]
        );
      }
    } catch (err) {
      console.error('[call:accept error]', err);
    }
  });

  // Legacy alias for call:accept
  socket.on('call:answer', async (data) => {
    try {
      const callerUserId = parseInt(data.callerId, 10);
      io.to(`user_call_${callerUserId}`).emit('call:answered', {
        callId: data.callId,
        responderId: userId,
        sdpAnswer: data.sdpAnswer,
        timestamp: Date.now()
      });

      if (data.callId) {
        await pool.query(
          "UPDATE calls SET status = 'CONNECTED', answered_at = NOW() WHERE id = ? OR uuid = ?",
          [data.callId, data.callId]
        );
      }
    } catch (err) {
      console.error('[call:answer error]', err);
    }
  });

  // 3. ICE CANDIDATE EXCHANGE
  socket.on('call:ice-candidate', ({ targetUserId, candidate, callId }) => {
    const target = parseInt(targetUserId, 10);
    if (!target) return;
    io.to(`user_call_${target}`).emit('call:ice-candidate', {
      callId,
      senderId: userId,
      candidate,
      timestamp: Date.now()
    });
  });

  // 4. DECLINE / REJECT CALL
  socket.on('call:decline', async ({ callId, callerId, reason = 'declined' }) => {
    try {
      const caller = parseInt(callerId, 10);
      io.to(`user_call_${caller}`).emit('call:rejected', {
        callId,
        responderId: userId,
        reason,
        timestamp: Date.now()
      });

      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'REJECTED', ended_at = NOW(), end_reason = ? WHERE id = ? OR uuid = ?",
          [reason, callId, callId]
        );
      }

      // Add declined call message in conversation
      const [c] = await pool.query('SELECT call_type FROM calls WHERE id = ? OR uuid = ? LIMIT 1', [callId, callId]);
      const callType = c.length > 0 ? c[0].call_type : 'VOICE';
      await recordCallMessageInConversation(io, {
        callerId: caller,
        receiverId: userId,
        callType,
        status: 'DECLINED',
        duration: 0
      });
    } catch (err) {
      console.error('[call:decline error]', err);
    }
  });

  // Legacy alias for reject
  socket.on('call:reject', async ({ callId, callerId, reason }) => {
    try {
      const caller = parseInt(callerId, 10);
      io.to(`user_call_${caller}`).emit('call:rejected', {
        callId,
        responderId: userId,
        reason: reason || 'declined',
        timestamp: Date.now()
      });

      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'REJECTED', ended_at = NOW(), end_reason = ? WHERE id = ? OR uuid = ?",
          [reason || 'declined', callId, callId]
        );
      }
    } catch (err) {
      console.error('[call:reject error]', err);
    }
  });

  // 5. CALL CANCEL (Caller cancels before receiver answers)
  socket.on('call:cancel', async ({ callId, receiverId }) => {
    try {
      const target = parseInt(receiverId, 10);
      io.to(`user_call_${target}`).emit('call:cancelled', {
        callId,
        callerId: userId,
        timestamp: Date.now()
      });

      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'CANCELLED', ended_at = NOW(), end_reason = 'caller_cancelled' WHERE id = ? OR uuid = ?",
          [callId, callId]
        );
      }

      // Record missed call in chat for receiver
      const [c] = await pool.query('SELECT call_type FROM calls WHERE id = ? OR uuid = ? LIMIT 1', [callId, callId]);
      const callType = c.length > 0 ? c[0].call_type : 'VOICE';
      await recordCallMessageInConversation(io, {
        callerId: userId,
        receiverId: target,
        callType,
        status: 'MISSED',
        duration: 0
      });
    } catch (err) {
      console.error('[call:cancel error]', err);
    }
  });

  // 6. CALL TIMEOUT (Unanswered call)
  socket.on('call:timeout', async ({ callId, receiverId }) => {
    try {
      const target = parseInt(receiverId, 10);
      io.to(`user_call_${target}`).emit('call:timeout', {
        callId,
        callerId: userId,
        timestamp: Date.now()
      });

      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'MISSED', ended_at = NOW(), end_reason = 'timeout' WHERE id = ? OR uuid = ?",
          [callId, callId]
        );
      }

      const [c] = await pool.query('SELECT call_type FROM calls WHERE id = ? OR uuid = ? LIMIT 1', [callId, callId]);
      const callType = c.length > 0 ? c[0].call_type : 'VOICE';
      await recordCallMessageInConversation(io, {
        callerId: userId,
        receiverId: target,
        callType,
        status: 'MISSED',
        duration: 0
      });
    } catch (err) {
      console.error('[call:timeout error]', err);
    }
  });

  // 7. END CALL (Normal termination)
  socket.on('call:end', async ({ callId, targetUserId, duration = 0, endReason = 'normal' }) => {
    try {
      const target = parseInt(targetUserId, 10);
      io.to(`user_call_${target}`).emit('call:ended', {
        callId,
        endedBy: userId,
        duration: duration || 0,
        endReason,
        timestamp: Date.now()
      });

      if (callId) {
        await pool.query(
          "UPDATE calls SET status = 'ENDED', ended_at = NOW(), duration = ?, end_reason = ? WHERE id = ? OR uuid = ?",
          [duration || 0, endReason, callId, callId]
        );
      }

      // Record completed call message in chat
      const [c] = await pool.query('SELECT caller_id, call_type FROM calls WHERE id = ? OR uuid = ? LIMIT 1', [callId, callId]);
      if (c.length > 0) {
        const caller = c[0].caller_id;
        const receiver = caller === userId ? target : userId;
        await recordCallMessageInConversation(io, {
          callerId: caller,
          receiverId: receiver,
          callType: c[0].call_type,
          status: 'ENDED',
          duration: duration || 0
        });
      }
    } catch (err) {
      console.error('[call:end error]', err);
    }
  });

  // 8. DISCONNECT CLEANUP
  socket.on('disconnect', () => {
    // Notify any active room if needed
  });
}

module.exports = setupCallSocket;
