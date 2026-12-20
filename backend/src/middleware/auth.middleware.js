const { verifyAccessToken } = require('../utils/jwt');
const pool = require('../config/database');
const { ACCOUNT_STATUS } = require('../config/constants');

async function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. No authentication token provided.',
      code: 'AUTH_TOKEN_MISSING'
    });
  }

  const verification = verifyAccessToken(token);
  if (!verification.valid) {
    return res.status(401).json({
      success: false,
      message: verification.expired ? 'Token has expired.' : 'Invalid authentication token.',
      code: verification.expired ? 'AUTH_TOKEN_EXPIRED' : 'AUTH_TOKEN_INVALID'
    });
  }

  try {
    const [rows] = await pool.query(
      'SELECT id, uuid, email, role, account_status FROM users WHERE id = ?',
      [verification.payload.userId]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'User belonging to this token no longer exists.',
        code: 'USER_NOT_FOUND'
      });
    }

    const user = rows[0];
    if (user.account_status !== ACCOUNT_STATUS.ACTIVE) {
      return res.status(403).json({
        success: false,
        message: `Your account is ${user.account_status.toLowerCase()}. Access denied.`,
        code: 'ACCOUNT_INACTIVE'
      });
    }

    req.user = {
      userId: user.id,
      uuid: user.uuid,
      email: user.email,
      role: user.role
    };

    next();
  } catch (error) {
    next(error);
  }
}

module.exports = authenticateToken;
