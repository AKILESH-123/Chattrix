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

  // POST /api/v1/notifications/device-token
  static async registerDeviceToken(req, res, next) {
    try {
      const userId = req.user.userId;
      const fcmToken = String(req.body?.fcmToken || req.body?.token || '').trim();
      const deviceType = String(req.body?.deviceType || 'android').trim().toLowerCase();

      if (!fcmToken) {
        return res.status(400).json({
          success: false,
          message: 'FCM device token is required.'
        });
      }

      await pool.query(
        `INSERT INTO user_device_tokens (user_id, fcm_token, device_type)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE user_id = VALUES(user_id), device_type = VALUES(device_type), updated_at = NOW()`,
        [userId, fcmToken, deviceType]
      );

      return res.status(200).json({
        success: true,
        message: 'Device token registered successfully.'
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/v1/notifications/device-token
  static async removeDeviceToken(req, res, next) {
    try {
      const userId = req.user.userId;
      const fcmToken = String(req.body?.fcmToken || req.body?.token || '').trim();

      if (fcmToken) {
        await pool.query(
          'DELETE FROM user_device_tokens WHERE user_id = ? AND fcm_token = ?',
          [userId, fcmToken]
        );
      } else {
        await pool.query(
          'DELETE FROM user_device_tokens WHERE user_id = ?',
          [userId]
        );
      }

      return res.status(200).json({
        success: true,
        message: 'Device token removed.'
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/v1/notifications/preferences
  static async getPreferences(req, res, next) {
    try {
      const userId = req.user.userId;
      const [rows] = await pool.query(
        'SELECT * FROM user_notification_preferences WHERE user_id = ?',
        [userId]
      );

      if (rows.length === 0) {
        return res.status(200).json({
          success: true,
          data: {
            preferences: {
              push_enabled: true,
              message_notifications: true,
              group_notifications: true,
              audio_call_notifications: true,
              video_call_notifications: true,
              sound_enabled: true,
              vibration_enabled: true,
              show_message_preview: true,
            }
          }
        });
      }

      const p = rows[0];
      return res.status(200).json({
        success: true,
        data: {
          preferences: {
            push_enabled: Boolean(p.push_enabled),
            message_notifications: Boolean(p.message_notifications),
            group_notifications: Boolean(p.group_notifications),
            audio_call_notifications: Boolean(p.audio_call_notifications),
            video_call_notifications: Boolean(p.video_call_notifications),
            sound_enabled: Boolean(p.sound_enabled),
            vibration_enabled: Boolean(p.vibration_enabled),
            show_message_preview: Boolean(p.show_message_preview),
          }
        }
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/v1/notifications/preferences
  static async updatePreferences(req, res, next) {
    try {
      const userId = req.user.userId;
      const body = req.body || {};

      const fields = {
        push_enabled: body.push_enabled !== undefined ? (body.push_enabled ? 1 : 0) : 1,
        message_notifications: body.message_notifications !== undefined ? (body.message_notifications ? 1 : 0) : 1,
        group_notifications: body.group_notifications !== undefined ? (body.group_notifications ? 1 : 0) : 1,
        audio_call_notifications: body.audio_call_notifications !== undefined ? (body.audio_call_notifications ? 1 : 0) : 1,
        video_call_notifications: body.video_call_notifications !== undefined ? (body.video_call_notifications ? 1 : 0) : 1,
        sound_enabled: body.sound_enabled !== undefined ? (body.sound_enabled ? 1 : 0) : 1,
        vibration_enabled: body.vibration_enabled !== undefined ? (body.vibration_enabled ? 1 : 0) : 1,
        show_message_preview: body.show_message_preview !== undefined ? (body.show_message_preview ? 1 : 0) : 1,
      };

      await pool.query(
        `INSERT INTO user_notification_preferences
         (user_id, push_enabled, message_notifications, group_notifications,
          audio_call_notifications, video_call_notifications, sound_enabled,
          vibration_enabled, show_message_preview)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
          push_enabled = VALUES(push_enabled),
          message_notifications = VALUES(message_notifications),
          group_notifications = VALUES(group_notifications),
          audio_call_notifications = VALUES(audio_call_notifications),
          video_call_notifications = VALUES(video_call_notifications),
          sound_enabled = VALUES(sound_enabled),
          vibration_enabled = VALUES(vibration_enabled),
          show_message_preview = VALUES(show_message_preview)`,
        [
          userId,
          fields.push_enabled,
          fields.message_notifications,
          fields.group_notifications,
          fields.audio_call_notifications,
          fields.video_call_notifications,
          fields.sound_enabled,
          fields.vibration_enabled,
          fields.show_message_preview,
        ]
      );

      return res.status(200).json({
        success: true,
        message: 'Notification preferences saved.',
        data: {
          preferences: Object.fromEntries(
            Object.entries(fields).map(([k, v]) => [k, Boolean(v)])
          )
        }
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = NotificationController;
