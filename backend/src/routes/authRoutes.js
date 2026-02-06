const express = require('express');
const router = express.Router();
const {
    register,
    login,
    getMe,
    updateProfile,
    uploadAvatar,
    verifyEmail,
    resendVerification,
    forgotPassword,
    resetPassword,
    sendSMSCode,
    verifySMSCode,
    verifyRequest
} = require('../controllers/authController');
const { protect } = require('../middleware/authMiddleware');
const { uploadAvatar: uploadAvatarMiddleware } = require('../config/cloudinary');
const { passwordResetLimiter, uploadLimiter, smsLimiter, apiLimiter } = require('../middleware/rateLimiter');

console.log('--- DEBUG AUTH ROUTES ---');
console.log('protect:', typeof protect);
console.log('getMe:', typeof getMe);
console.log('register:', typeof register);
console.log('login:', typeof login);
console.log('resendVerification:', typeof resendVerification);
console.log('-------------------------');

// Public routes
router.post('/register', apiLimiter, register);
router.post('/login', apiLimiter, login);

// Email verification
router.get('/verify-email/:token', verifyEmail);
router.post('/resend-verification', protect, resendVerification);

// Password reset
router.post('/forgot-password', passwordResetLimiter, forgotPassword);
router.put('/reset-password/:token', passwordResetLimiter, resetPassword);

// Protected routes
router.get('/me', protect, getMe);
router.put('/profile', protect, updateProfile);
router.post('/upload-avatar', protect, uploadLimiter, uploadAvatarMiddleware.single('avatar'), uploadAvatar);

// SMS verification
router.post('/send-sms-code', protect, smsLimiter, sendSMSCode);
router.post('/verify-sms-code', protect, verifySMSCode);
router.post('/verify-request', protect, verifyRequest);

module.exports = router;
