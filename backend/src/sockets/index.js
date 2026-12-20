const { verifyAccessToken } = require('../utils/jwt');
const pool = require('../config/database');
const { setupPresenceSocket } = require('./presence.socket');
const setupChatSocket = require('./chat.socket');
const setupCallSocket = require('./call.socket');

let ioInstance = null;

function initSocketHandlers(io) {
  ioInstance = io;
  // Authentication middleware for Socket.IO
  io.use(async (socket, next) => {
    try {
      const token = socket.handshake.auth.token || socket.handshake.headers['authorization'];
      if (!token) {
        return next(new Error('Authentication token required.'));
      }

      const cleanToken = token.startsWith('Bearer ') ? token.slice(7) : token;
      const verification = verifyAccessToken(cleanToken);

      if (!verification.valid) {
        return next(new Error('Invalid or expired socket auth token.'));
      }

      const [rows] = await pool.query(
        `SELECT u.id, u.uuid, u.email, u.role, p.full_name, p.username 
         FROM users u
         LEFT JOIN user_profiles p ON u.id = p.user_id
         WHERE u.id = ? AND u.account_status = 'ACTIVE'`,
        [verification.payload.userId]
      );

      if (rows.length === 0) {
        return next(new Error('User account is inactive or not found.'));
      }

      const user = rows[0];
      socket.user = {
        userId: user.id,
        uuid: user.uuid,
        email: user.email,
        role: user.role,
        fullName: user.full_name,
        username: user.username
      };

      next();
    } catch (err) {
      next(new Error('Socket authentication failed: ' + err.message));
    }
  });

  io.on('connection', (socket) => {
    console.log(`[Socket.IO] User connected: ${socket.user.email} (ID: ${socket.user.userId}, Socket: ${socket.id})`);

    // Automatically join personal room for individual broadcasts (read receipts, delivery, direct messages)
    socket.join(`user_${socket.user.userId}`);

    // Attach domain socket handlers
    setupPresenceSocket(io, socket);
    setupChatSocket(io, socket);
    setupCallSocket(io, socket);

    socket.on('error', (err) => {
      console.error(`[Socket.IO Error] Socket ${socket.id}:`, err);
    });
  });
}

function getIO() {
  return ioInstance;
}

module.exports = initSocketHandlers;
module.exports.getIO = getIO;

