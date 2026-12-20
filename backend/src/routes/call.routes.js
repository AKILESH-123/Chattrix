const express = require('express');
const router = express.Router();
const CallController = require('../controllers/call.controller');
const authenticateToken = require('../middleware/auth.middleware');

router.get('/ice-servers', authenticateToken, CallController.getIceServers);
router.get('/', authenticateToken, CallController.getCallHistory);
router.post('/', authenticateToken, CallController.initiateCall);
router.put('/:id', authenticateToken, CallController.updateCallStatus);
router.delete('/:id', authenticateToken, CallController.deleteCall);
router.delete('/', authenticateToken, CallController.clearCallHistory);

module.exports = router;
