const express = require('express');
const router = express.Router();
const ConversationController = require('../controllers/conversation.controller');
const authenticateToken = require('../middleware/auth.middleware');

router.get('/', authenticateToken, ConversationController.getConversations);
router.post('/', authenticateToken, ConversationController.createConversation);
router.get('/:id', authenticateToken, ConversationController.getConversationById);
router.post('/:id/read', authenticateToken, ConversationController.markConversationAsRead);
router.post('/:id/mute', authenticateToken, ConversationController.muteConversation);
router.post('/:id/disappearing', authenticateToken, ConversationController.setDisappearingMessages);
router.post('/:id/theme', authenticateToken, ConversationController.setChatTheme);
router.post('/:id/clear', authenticateToken, ConversationController.clearChat);
router.post('/:id/members', authenticateToken, ConversationController.addMembers);
router.delete('/:id/members/:userId', authenticateToken, ConversationController.removeMember);
router.delete('/:id', authenticateToken, ConversationController.deleteConversation);

module.exports = router;

