const express = require('express');
const router = express.Router();
const AdminController = require('../controllers/admin.controller');
const NavbarController = require('../controllers/navbar.controller');
const requireAdmin = require('../middleware/admin.middleware');

// Public admin login
router.post('/login', AdminController.login);

// Protected admin endpoints
router.get('/dashboard', requireAdmin, AdminController.getDashboardStats);
router.get('/users', requireAdmin, AdminController.getUsers);
router.get('/users/:id', requireAdmin, AdminController.getUserDetails);
router.put('/users/:id/status', requireAdmin, AdminController.updateUserStatus);
router.delete('/users/:id', requireAdmin, AdminController.deleteUser);
router.post('/users/:id/email', requireAdmin, AdminController.sendUserEmail);
router.get('/audit-logs', requireAdmin, AdminController.getAuditLogs);
router.get('/conversations', requireAdmin, AdminController.getConversations);
router.get('/reports', requireAdmin, AdminController.getReports);
router.put('/reports/:id', requireAdmin, AdminController.updateReportStatus);
router.get('/calls', requireAdmin, AdminController.getCallAnalytics);
router.get('/settings', requireAdmin, AdminController.getSettings);
router.put('/settings', requireAdmin, AdminController.updateSettings);
router.get('/database', requireAdmin, AdminController.getDatabaseHealth);

// Dynamic Mobile Navbar Management
router.get('/navbar', requireAdmin, NavbarController.getAdminItems);
router.post('/navbar', requireAdmin, NavbarController.createItem);
router.put('/navbar/reorder', requireAdmin, NavbarController.reorderItems);
router.post('/navbar/reset', requireAdmin, NavbarController.resetDefaults);
router.post('/navbar/publish', requireAdmin, NavbarController.publishConfig);
router.put('/navbar/:id', requireAdmin, NavbarController.updateItem);
router.delete('/navbar/:id', requireAdmin, NavbarController.deleteItem);

module.exports = router;
