const pool = require('../config/database');

class NotificationController {
  // GET /api/v1/notifications
  static async getNotifications(req, res, next) {
    try {
      const userId = req.user.userId;

      const [notifications] = await pool.query(
        `SELECT * FROM notifications 
         WHERE user_id = ? 
         ORDER BY created_at DESC 
         LIMIT 50`,
        [userId]
      );

      return res.status(200).json({
        success: true,
        data: { notifications }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/notifications/:id/read
  static async markAsRead(req, res, next) {
    try {
      const userId = req.user.userId;
      const notifId = req.params.id;

      await pool.query(
        'UPDATE notifications SET is_read = TRUE WHERE id = ? AND user_id = ?',
        [notifId, userId]
      );

      return res.status(200).json({
        success: true,
        message: 'Notification marked as read.'
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/notifications/read-all
  static async markAllAsRead(req, res, next) {
    try {
      const userId = req.user.userId;

      await pool.query(
        'UPDATE notifications SET is_read = TRUE WHERE user_id = ?',
        [userId]
      );

      return res.status(200).json({
        success: true,
        message: 'All notifications marked as read.'
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = NotificationController;
