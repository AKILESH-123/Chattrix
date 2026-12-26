const express = require('express');
const router = express.Router();
const authenticateToken = require('../middleware/auth.middleware');
const GameController = require('../controllers/game.controller');

router.get('/', authenticateToken, GameController.getGames);
router.get('/friends', authenticateToken, GameController.getEligibleFriends);
router.get('/invitations', authenticateToken, GameController.getInvitations);
router.post('/invitations', authenticateToken, GameController.createInvitation);
router.post('/invitations/:id/accept', authenticateToken, GameController.acceptInvitation);
router.post('/invitations/:id/reject', authenticateToken, GameController.rejectInvitation);
router.post('/invitations/:id/cancel', authenticateToken, GameController.cancelInvitation);
router.get('/rooms/:roomId', authenticateToken, GameController.getRoomStatus);
router.post('/rooms/:roomId/start', authenticateToken, GameController.startGame);
router.get('/history', authenticateToken, GameController.getHistory);

module.exports = router;
