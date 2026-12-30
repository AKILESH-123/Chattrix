const pool = require('../config/database');
const crypto = require('crypto');

function generateRoomCode() {
  return crypto.randomBytes(3).toString('hex').toUpperCase();
}

// GET /api/v1/games
exports.getGames = async (req, res, next) => {
  try {
    const [games] = await pool.query(
      `SELECT id, game_key, name, description, min_players, max_players, is_enabled, configuration
       FROM games
       WHERE is_enabled = 1
       ORDER BY id ASC`
    );
    return res.status(200).json({
      success: true,
      data: { games },
    });
  } catch (err) {
    next(err);
  }
};

// GET /api/v1/games/friends
exports.getEligibleFriends = async (req, res, next) => {
  try {
    const userId = req.user.userId;
    const [friends] = await pool.query(
      `SELECT u.id, u.username, u.email, u.username AS display_name, u.is_online
       FROM contacts c
       INNER JOIN users u ON u.id = c.contact_user_id
       WHERE c.user_id = ?
       ORDER BY u.is_online DESC, u.username ASC`,
      [userId]
    );
    return res.status(200).json({
      success: true,
      data: { friends },
    });
  } catch (err) {
    next(err);
  }
};

// GET /api/v1/games/invitations
exports.getInvitations = async (req, res, next) => {
  try {
    const userId = req.user.userId;
    // Mark expired pending invitations
    await pool.query(
      `UPDATE game_invitations SET status = 'expired' WHERE status = 'pending' AND expires_at <= NOW()`
    );
    const [invitations] = await pool.query(
      `SELECT gi.id, gi.room_id, gi.sender_user_id, gi.recipient_user_id,
              gi.status, gi.expires_at, gi.created_at,
              gr.room_code, g.game_key, g.name AS game_name,
              COALESCE(NULLIF(u.username, ''), u.email) AS sender_name,
              NULL AS sender_avatar
       FROM game_invitations gi
       INNER JOIN game_rooms gr ON gr.id = gi.room_id
       INNER JOIN games g ON g.id = gr.game_id
       INNER JOIN users u ON u.id = gi.sender_user_id
       WHERE gi.recipient_user_id = ? OR gi.sender_user_id = ?
       ORDER BY gi.created_at DESC
       LIMIT 30`,
      [userId, userId]
    );
    return res.status(200).json({
      success: true,
      data: { invitations },
    });
  } catch (err) {
    next(err);
  }
};

// POST /api/v1/games/invitations
exports.createInvitation = async (req, res, next) => {
  const conn = await pool.getConnection();
  try {
    const hostUserId = req.user.userId;
    const gameKey = String(req.body?.gameKey || '').trim();
    const recipientIds = Array.isArray(req.body?.recipientIds)
      ? [...new Set(req.body.recipientIds.map((x) => Number(x)).filter((x) => x && x !== hostUserId))]
      : [];

    if (!gameKey || recipientIds.length === 0) {
      conn.release();
      return res.status(400).json({
        success: false,
        message: 'Game key and at least one friend are required.',
      });
    }

    const [gameRows] = await pool.query(
      'SELECT * FROM games WHERE game_key = ? AND is_enabled = 1 LIMIT 1',
      [gameKey]
    );
    if (gameRows.length === 0) {
      conn.release();
      return res.status(404).json({ success: false, message: 'Game not found.' });
    }
    const game = gameRows[0];

    await conn.beginTransaction();
    const roomCode = generateRoomCode();
    const [roomRes] = await conn.query(
      `INSERT INTO game_rooms (room_code, game_id, host_user_id, max_players, current_players, expires_at)
       VALUES (?, ?, ?, ?, 1, DATE_ADD(NOW(), INTERVAL 30 MINUTE))`,
      [roomCode, game.id, hostUserId, game.max_players]
    );
    const roomId = roomRes.insertId;

    await conn.query(
      `INSERT INTO game_room_players (room_id, user_id, role, player_order, ready_status)
       VALUES (?, ?, 'host', 0, 1)`,
      [roomId, hostUserId]
    );

    const createdInvites = [];
    for (const rid of recipientIds.slice(0, game.max_players - 1)) {
      const [invRes] = await conn.query(
        `INSERT INTO game_invitations (room_id, sender_user_id, recipient_user_id, status, expires_at)
         VALUES (?, ?, ?, 'pending', DATE_ADD(NOW(), INTERVAL 2 MINUTE))`,
        [roomId, hostUserId, rid]
      );
      createdInvites.push({ id: invRes.insertId, recipient_user_id: rid });
    }

    await conn.commit();
    conn.release();

    const io = req.app.get('io');
    if (io) {
      for (const inv of createdInvites) {
        io.to(`user_${inv.recipient_user_id}`).emit('game:invitation:received', {
          invitationId: inv.id,
          roomId,
          roomCode,
          gameKey: game.game_key,
          gameName: game.name,
          senderUserId: hostUserId,
        });
      }
    }

    return res.status(201).json({
      success: true,
      message: `Invited ${createdInvites.length} friend(s) to ${game.name}!`,
      data: { roomId, roomCode, game, invitations: createdInvites },
    });
  } catch (err) {
    await conn.rollback();
    conn.release();
    next(err);
  }
};

// POST /api/v1/games/invitations/:id/accept
exports.acceptInvitation = async (req, res, next) => {
  const conn = await pool.getConnection();
  try {
    const userId = req.user.userId;
    const invId = Number(req.params.id);

    const [rows] = await conn.query(
      `SELECT * FROM game_invitations WHERE id = ? AND recipient_user_id = ? LIMIT 1`,
      [invId, userId]
    );
    if (rows.length === 0) {
      conn.release();
      return res.status(404).json({ success: false, message: 'Invitation not found.' });
    }
    const inv = rows[0];
    if (inv.status !== 'pending') {
      conn.release();
      return res.status(400).json({ success: false, message: `Invitation is ${inv.status}.` });
    }

    await conn.beginTransaction();
    await conn.query(
      `UPDATE game_invitations SET status = 'accepted', responded_at = NOW() WHERE id = ?`,
      [invId]
    );
    await conn.query(
      `INSERT IGNORE INTO game_room_players (room_id, user_id, role, ready_status)
       VALUES (?, ?, 'player', 1)`,
      [inv.room_id, userId]
    );
    await conn.query(
      `UPDATE game_rooms SET current_players = (SELECT COUNT(*) FROM game_room_players WHERE room_id = ? AND left_at IS NULL) WHERE id = ?`,
      [inv.room_id, inv.room_id]
    );
    await conn.commit();
    conn.release();

    const io = req.app.get('io');
    if (io) {
      io.to(`game_room_${inv.room_id}`).emit('game:player:joined', { roomId: inv.room_id, userId });
    }

    return res.status(200).json({
      success: true,
      message: 'Invitation accepted!',
      data: { roomId: inv.room_id },
    });
  } catch (err) {
    await conn.rollback();
    conn.release();
    next(err);
  }
};

// POST /api/v1/games/invitations/:id/reject
exports.rejectInvitation = async (req, res, next) => {
  try {
    const userId = req.user.userId;
    const invId = Number(req.params.id);
    await pool.query(
      `UPDATE game_invitations SET status = 'rejected', responded_at = NOW()
       WHERE id = ? AND recipient_user_id = ? AND status = 'pending'`,
      [invId, userId]
    );
    return res.status(200).json({ success: true, message: 'Invitation declined.' });
  } catch (err) {
    next(err);
  }
};

// POST /api/v1/games/invitations/:id/cancel
exports.cancelInvitation = async (req, res, next) => {
  try {
    const userId = req.user.userId;
    const invId = Number(req.params.id);
    await pool.query(
      `UPDATE game_invitations SET status = 'cancelled', responded_at = NOW()
       WHERE id = ? AND sender_user_id = ? AND status = 'pending'`,
      [invId, userId]
    );
    return res.status(200).json({ success: true, message: 'Invitation cancelled.' });
  } catch (err) {
    next(err);
  }
};

// GET /api/v1/games/rooms/:roomId
exports.getRoomStatus = async (req, res, next) => {
  try {
    const roomId = Number(req.params.roomId);
    const [rooms] = await pool.query(
      `SELECT gr.*, g.game_key, g.name AS game_name, g.min_players, g.max_players
       FROM game_rooms gr
       INNER JOIN games g ON g.id = gr.game_id
       WHERE gr.id = ? LIMIT 1`,
      [roomId]
    );
    if (rooms.length === 0) {
      return res.status(404).json({ success: false, message: 'Room not found.' });
    }
    const [invitations] = await pool.query(
      `SELECT gi.id, gi.recipient_user_id, gi.status, gi.expires_at,
              COALESCE(NULLIF(u.username, ''), u.email) AS recipient_name,
              NULL AS recipient_avatar
       FROM game_invitations gi
       INNER JOIN users u ON u.id = gi.recipient_user_id
       WHERE gi.room_id = ?`,
      [roomId]
    );
    const totalInvited = invitations.length;
    const acceptedCount = invitations.filter((i) => i.status === 'accepted').length;
    const pendingCount = invitations.filter((i) => i.status === 'pending').length;
    const canStart = totalInvited > 0 && acceptedCount === totalInvited;

    return res.status(200).json({
      success: true,
      data: {
        room: rooms[0],
        invitations,
        totalInvited,
        acceptedCount,
        pendingCount,
        canStart,
      },
    });
  } catch (err) {
    next(err);
  }
};

// POST /api/v1/games/rooms/:roomId/start
exports.startGame = async (req, res, next) => {
  try {
    const userId = req.user.userId;
    const roomId = Number(req.params.roomId);

    const [rooms] = await pool.query('SELECT * FROM game_rooms WHERE id = ? LIMIT 1', [roomId]);
    if (rooms.length === 0) {
      return res.status(404).json({ success: false, message: 'Room not found.' });
    }
    const room = rooms[0];
    if (Number(room.host_user_id) !== Number(userId)) {
      return res.status(403).json({ success: false, message: 'Only the host can start the game.' });
    }

    const [invitations] = await pool.query(
      'SELECT status FROM game_invitations WHERE room_id = ?',
      [roomId]
    );
    const totalInvited = invitations.length;
    const acceptedCount = invitations.filter((i) => i.status === 'accepted').length;

    if (totalInvited === 0 || acceptedCount < totalInvited) {
      return res.status(400).json({
        success: false,
        message: `Waiting for all invited friends to accept (${acceptedCount}/${totalInvited} accepted).`,
      });
    }

    await pool.query(
      `UPDATE game_rooms SET status = 'active', started_at = NOW() WHERE id = ?`,
      [roomId]
    );

    const io = req.app.get('io');
    if (io) {
      io.to(`game_room_${roomId}`).emit('game:started', { roomId });
    }

    return res.status(200).json({
      success: true,
      message: 'All players accepted! Game started.',
      data: { roomId, status: 'active' },
    });
  } catch (err) {
    next(err);
  }
};

// GET /api/v1/games/history
exports.getHistory = async (req, res, next) => {
  try {
    const userId = req.user.userId;
    const [history] = await pool.query(
      `SELECT grs.id, grs.score, grs.rank_pos, grs.result_status, grs.created_at,
              g.name AS game_name, g.game_key
       FROM game_results grs
       INNER JOIN game_sessions gs ON gs.id = grs.session_id
       INNER JOIN games g ON g.id = gs.game_id
       WHERE grs.user_id = ?
       ORDER BY grs.created_at DESC
       LIMIT 30`,
      [userId]
    );
    return res.status(200).json({
      success: true,
      data: { history },
    });
  } catch (err) {
    next(err);
  }
};
