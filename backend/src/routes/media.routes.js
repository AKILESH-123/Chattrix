const express = require('express');
const router = express.Router();
const MediaController = require('../controllers/media.controller');
const authenticateToken = require('../middleware/auth.middleware');
const upload = require('../middleware/upload.middleware');

router.post('/upload', authenticateToken, upload.single('file'), MediaController.uploadFile);
router.post('/register', authenticateToken, MediaController.registerMedia);
router.get('/conversation/:conversationId', authenticateToken, MediaController.getConversationMedia);

module.exports = router;
