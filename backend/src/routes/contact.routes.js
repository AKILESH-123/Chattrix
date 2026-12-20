const express = require('express');
const router = express.Router();
const ContactController = require('../controllers/contact.controller');
const authenticateToken = require('../middleware/auth.middleware');

router.get('/', authenticateToken, ContactController.getContacts);
router.post('/', authenticateToken, ContactController.addContact);
router.post('/add-by-email', authenticateToken, ContactController.addContactByEmail);
router.get('/requests', authenticateToken, ContactController.getContactRequests);
router.post('/requests/:id/accept', authenticateToken, ContactController.acceptContactRequest);
router.post('/requests/:id/reject', authenticateToken, ContactController.rejectContactRequest);
router.delete('/requests/:id', authenticateToken, ContactController.cancelContactRequest);
router.delete('/:contactUserId', authenticateToken, ContactController.deleteContact);

module.exports = router;
