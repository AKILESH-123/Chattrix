const express = require('express');
const router = express.Router();
const MessageController = require('../controllers/message.controller');
const authenticateToken = require('../middleware/auth.middleware');

router.get('/:conversationId', authenticateToken, MessageController.getMessages);
router.post('/', authenticateToken, MessageController.sendMessage);
router.put('/:id', authenticateToken, MessageController.editMessage);
router.delete('/:id', authenticateToken, MessageController.deleteMessage);
router.post('/:id/reactions', authenticateToken, MessageController.reactToMessage);

module.exports = router;
