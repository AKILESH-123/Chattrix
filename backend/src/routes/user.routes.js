const express = require('express');
const router = express.Router();
const UserController = require('../controllers/user.controller');
const ContactController = require('../controllers/contact.controller');
const authenticateToken = require('../middleware/auth.middleware');
const upload = require('../middleware/upload.middleware');

router.get('/me', authenticateToken, UserController.getMe);
router.put('/me', authenticateToken, UserController.updateMe);
router.get('/me/settings', authenticateToken, UserController.getUserSettings);
router.put('/me/settings', authenticateToken, UserController.updateUserSettings);
router.post('/me/avatar', authenticateToken, upload.single('avatar'), UserController.updateAvatar);
router.put('/me/password', authenticateToken, UserController.changePassword);
router.put('/me/email', authenticateToken, UserController.changeEmail);
router.delete('/me', authenticateToken, UserController.deleteAccount);
router.get('/search', authenticateToken, UserController.searchUsers);
router.get('/blocked', authenticateToken, ContactController.getBlockedUsers);
router.post('/:id/block', authenticateToken, ContactController.blockUser);
router.delete('/:id/block', authenticateToken, ContactController.unblockUser);
router.get('/:id', authenticateToken, UserController.getUserById);

module.exports = router;


