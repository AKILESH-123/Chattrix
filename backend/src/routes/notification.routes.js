const express = require('express');
const router = express.Router();
const NotificationController = require('../controllers/notification.controller');
const authenticateToken = require('../middleware/auth.middleware');

router.get('/', authenticateToken, NotificationController.getNotifications);
router.put('/:id/read', authenticateToken, NotificationController.markAsRead);
router.put('/read-all', authenticateToken, NotificationController.markAllAsRead);

// Device Token & Notification Preferences
router.post('/device-token', authenticateToken, NotificationController.registerDeviceToken);
router.delete('/device-token', authenticateToken, NotificationController.removeDeviceToken);
router.get('/preferences', authenticateToken, NotificationController.getPreferences);
router.put('/preferences', authenticateToken, NotificationController.updatePreferences);

module.exports = router;
