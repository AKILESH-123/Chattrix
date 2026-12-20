const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'chattrix_jwt_super_secret_production_key_2026_xyz987';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '7d';
const JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || 'chattrix_refresh_super_secret_production_key_2026_abc123';
const JWT_REFRESH_EXPIRES_IN = process.env.JWT_REFRESH_EXPIRES_IN || '30d';

function generateAccessToken(payload) {
  return jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });
}

function generateRefreshToken(payload) {
  return jwt.sign(payload, JWT_REFRESH_SECRET, { expiresIn: JWT_REFRESH_EXPIRES_IN });
}

function verifyAccessToken(token) {
  try {
    return { valid: true, payload: jwt.verify(token, JWT_SECRET), expired: false };
  } catch (error) {
    return {
      valid: false,
      payload: null,
      expired: error.name === 'TokenExpiredError',
      error: error.message
    };
  }
}

function verifyRefreshToken(token) {
  try {
    return { valid: true, payload: jwt.verify(token, JWT_REFRESH_SECRET), expired: false };
  } catch (error) {
    return {
      valid: false,
      payload: null,
      expired: error.name === 'TokenExpiredError',
      error: error.message
    };
  }
}

module.exports = {
  generateAccessToken,
  generateRefreshToken,
  verifyAccessToken,
  verifyRefreshToken
};
