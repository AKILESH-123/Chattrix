const express = require('express');
const router = express.Router();
const ReportController = require('../controllers/report.controller');
const authenticateToken = require('../middleware/auth.middleware');

router.post('/', authenticateToken, ReportController.createReport);

module.exports = router;
