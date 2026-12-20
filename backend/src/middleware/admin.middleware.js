const authenticateToken = require('./auth.middleware');
const { USER_ROLES } = require('../config/constants');

function requireAdmin(req, res, next) {
  authenticateToken(req, res, () => {
    if (req.user && req.user.role === USER_ROLES.ADMIN) {
      return next();
    }
    return res.status(403).json({
      success: false,
      message: 'Access forbidden. Administrator privileges required.',
      code: 'FORBIDDEN_NOT_ADMIN'
    });
  });
}

module.exports = requireAdmin;
