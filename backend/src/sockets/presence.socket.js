const pool = require('../config/database');

// In-memory mapping of active connected users: userId -> Set of socket IDs
const onlineUsers = new Map();

function setupPresenceSocket(io, socket) {
  const userId = socket.user.userId;

  // Add socket to user's set of active connections
  if (!onlineUsers.has(userId)) {
    onlineUsers.set(userId, new Set());
    
    // First active socket for this user -> Mark online in MySQL
    pool.query('UPDATE user_profiles SET is_online = TRUE WHERE user_id = ?', [userId])
      .catch(err => console.error('[Presence Error]', err));

    // Broadcast user online status
    socket.broadcast.emit('user:online', {
      userId,
      isOnline: true
    });

    // When user comes online, mark all pending SENT messages waiting for this user as DELIVERED
    (async () => {
      try {
        const [pendingSent] = await pool.query(
          `SELECT m.id, m.conversation_id, m.sender_id 
           FROM messages m
           JOIN conversation_members cm ON m.conversation_id = cm.conversation_id
           WHERE cm.user_id = ? AND cm.left_at IS NULL
             AND m.sender_id != ? AND m.status = 'SENT'`,
          [userId, userId]
        );

        if (pendingSent.length > 0) {
          const ids = pendingSent.map(p => p.id);
          await pool.query(
            "UPDATE messages SET status = 'DELIVERED', delivered_at = NOW(), updated_at = NOW() WHERE id IN (?)",
            [ids]
          );

          // Group by conversation and sender to emit delivery receipts
          for (const msg of pendingSent) {
            const payload = {
              messageId: msg.id,
              conversationId: msg.conversation_id,
              deliveredTo: userId
            };
            io.to(`conv_${msg.conversation_id}`).emit('message:delivered', payload);
            io.to(`user_${msg.sender_id}`).emit('message:delivered', payload);
          }
        }
      } catch (e) {
        console.error('[Auto Delivery On Connect Error]', e);
      }
    })();
  }

  onlineUsers.get(userId).add(socket.id);

  // Heartbeat / ping
  socket.on('presence:heartbeat', () => {
    // Keep alive acknowledgement
    socket.emit('presence:pong', { timestamp: Date.now() });
  });

  // Handle disconnection
  socket.on('disconnect', () => {
    if (onlineUsers.has(userId)) {
      const userSockets = onlineUsers.get(userId);
      userSockets.delete(socket.id);

      if (userSockets.size === 0) {
        onlineUsers.delete(userId);

        const now = new Date();
        pool.query('UPDATE user_profiles SET is_online = FALSE, last_seen = ? WHERE user_id = ?', [now, userId])
          .catch(err => console.error('[Presence Error]', err));

        // Broadcast user offline status
        socket.broadcast.emit('user:offline', {
          userId,
          isOnline: false,
          lastSeen: now.toISOString()
        });
      }
    }
  });
}

module.exports = {
  setupPresenceSocket,
  onlineUsers
};
