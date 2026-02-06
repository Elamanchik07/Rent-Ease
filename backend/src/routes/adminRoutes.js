const express = require('express');
const router = express.Router();
const {
    adminLogin,
    getUsers,
    blockUser,
    verifyUserByAdmin,
    deleteUser,
    getProperties,
    updatePropertyStatus,
    deleteProperty,
    getStats,
    getChats,
    deleteChat
} = require('../controllers/adminController');
const { protectAdmin } = require('../middleware/authMiddleware');
const { apiLimiter } = require('../middleware/rateLimiter');

// Public route
router.post('/login', apiLimiter, adminLogin);

// Protected admin routes
router.get('/stats', protectAdmin, getStats);

// Users management
router.get('/users', protectAdmin, getUsers);
router.put('/users/:id/block', protectAdmin, blockUser);
router.put('/users/:id/verify', protectAdmin, verifyUserByAdmin);
router.delete('/users/:id', protectAdmin, deleteUser);

// Properties management
router.get('/properties', protectAdmin, getProperties);
router.put('/properties/:id/status', protectAdmin, updatePropertyStatus);
router.delete('/properties/:id', protectAdmin, deleteProperty);

// Chats management
router.get('/chats', protectAdmin, getChats);
router.delete('/chats/:id', protectAdmin, deleteChat);

module.exports = router;
