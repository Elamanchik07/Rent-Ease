const User = require('../models/User');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const { sendPasswordResetEmail, sendVerificationEmail, sendWelcomeEmail } = require('../services/emailService');
const { sendVerificationSMS, generateVerificationCode, validatePhoneNumber } = require('../services/smsService');

// Generate JWT
const generateToken = (userId, role) => {
    return jwt.sign({ userId, role }, process.env.JWT_SECRET, {
        expiresIn: '30d',
    });
};

// @desc    Register user
// @route   POST /api/auth/register
// @access  Public
exports.register = async (req, res) => {
    try {
        const { fullName, email, password, role, acceptedTerms } = req.body;

        if (!acceptedTerms) {
            return res.status(400).json({ message: 'Вы должны принять условия использования' });
        }

        const userExists = await User.findOne({ email });
        if (userExists) {
            return res.status(400).json({ message: 'Пользователь уже существует' });
        }

        // Get client IP
        const clientIp = req.headers['x-forwarded-for'] || req.connection.remoteAddress;

        const user = await User.create({
            fullName,
            email,
            password,
            role: role || 'tenant',
            acceptedTerms,
            acceptedAt: Date.now(),
            acceptedPrivacyAt: Date.now(),
            acceptedIp: clientIp
        });

        // Generate email verification token
        const verificationToken = user.getVerificationToken();
        await user.save();

        // Send verification email
        try {
            await sendVerificationEmail(email, verificationToken);
        } catch (emailError) {
            console.error('Verification email error:', emailError);
            // Continue with registration even if email fails
        }

        res.status(201).json({
            success: true,
            message: 'Регистрация успешна! Проверьте email для подтверждения.',
            user: {
                _id: user.id,
                fullName: user.fullName,
                email: user.email,
                role: user.role,
                emailVerified: user.emailVerified
            },
            token: generateToken(user._id, user.role)
        });
    } catch (error) {
        console.error('Register error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Login user
// @route   POST /api/auth/login
// @access  Public
exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;

        const user = await User.findOne({ email }).select('+password');

        if (!user) {
            return res.status(401).json({ message: 'Неверные учетные данные' });
        }

        // Check if user is blocked
        if (user.isBlocked) {
            return res.status(403).json({
                message: `Ваш аккаунт заблокирован. Причина: ${user.blockedReason || 'Нарушение правил'}`
            });
        }

        if (!(await user.matchPassword(password))) {
            return res.status(401).json({ message: 'Неверные учетные данные' });
        }

        res.json({
            success: true,
            user: {
                _id: user.id,
                fullName: user.fullName,
                email: user.email,
                role: user.role,
                avatarUrl: user.avatarUrl,
                phone: user.phone,
                phoneVerified: user.phoneVerified,
                whatsapp: user.whatsapp,
                city: user.city,
                emailVerified: user.emailVerified,
                verificationStatus: user.verificationStatus
            },
            token: generateToken(user._id, user.role)
        });
    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Verify email
// @route   GET /api/auth/verify-email/:token
// @access  Public
exports.verifyEmail = async (req, res) => {
    try {
        const verificationToken = crypto
            .createHash('sha256')
            .update(req.params.token)
            .digest('hex');

        const user = await User.findOne({
            verificationToken,
            verificationTokenExpire: { $gt: Date.now() }
        });

        if (!user) {
            return res.status(400).send('<h1>Неверный или истёкший токен верификации</h1><p>Токен может быть уже использован или истёк срок действия.</p>');
        }

        user.emailVerified = true;
        user.verificationToken = undefined;
        user.verificationTokenExpire = undefined;
        await user.save();

        // Send welcome email
        try {
            await sendWelcomeEmail(user.email, user.fullName);
        } catch (error) {
            console.error('Welcome email error:', error);
        }

        res.status(200).send('<h1 style="color: #4CAF50;">✅ Email успешно подтверждён!</h1><p>Вы можете вернуться в приложение и продолжить использование.</p>');
    } catch (error) {
        console.error('VerifyEmail error:', error);
        res.status(500).send('<h1>Ошибка сервера</h1>');
    }
};

// @desc    Resend email verification
// @route   POST /api/auth/resend-verification
// @access  Private
exports.resendVerification = async (req, res) => {
    try {
        const user = await User.findById(req.user.id);

        if (user.emailVerified) {
            return res.status(400).json({ message: 'Email уже подтверждён' });
        }

        // Generate new token
        const verificationToken = user.getVerificationToken();
        await user.save();

        // Send email
        await sendVerificationEmail(user.email, verificationToken);

        res.json({ success: true, message: 'Письмо отправлено повторно' });
    } catch (error) {
        console.error('Resend verification error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Forgot password - send reset link
// @route   POST /api/auth/forgot-password
// @access  Public
exports.forgotPassword = async (req, res) => {
    try {
        const { email } = req.body;

        const user = await User.findOne({ email });

        // ALWAYS return same response (security)
        const successResponse = {
            success: true,
            message: 'Если email существует, письмо со ссылкой отправлено'
        };

        if (!user) {
            return res.status(200).json(successResponse);
        }

        // Generate reset token
        const resetToken = user.getResetPasswordToken();
        await user.save();

        // Send email with link
        try {
            await sendPasswordResetEmail(user.email, resetToken);
            res.status(200).json(successResponse);
        } catch (emailError) {
            user.resetPasswordToken = undefined;
            user.resetPasswordExpire = undefined;
            await user.save();

            console.error('Reset email error:', emailError);
            res.status(500).json({ message: 'Не удалось отправить email' });
        }
    } catch (error) {
        console.error('ForgotPassword error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Reset password with token
// @route   PUT /api/auth/reset-password/:token
// @access  Public
exports.resetPassword = async (req, res) => {
    try {
        const { newPassword } = req.body;

        if (!newPassword || newPassword.length < 6) {
            return res.status(400).json({ message: 'Пароль должен быть не менее 6 символов' });
        }

        // Hash token from URL
        const resetPasswordToken = crypto
            .createHash('sha256')
            .update(req.params.token)
            .digest('hex');

        const user = await User.findOne({
            resetPasswordToken,
            resetPasswordExpire: { $gt: Date.now() }
        }).select('+resetPasswordToken +resetPasswordExpire');

        if (!user) {
            return res.status(400).json({ message: 'Неверный или истёкший токен' });
        }

        // Set new password
        user.password = newPassword;
        user.resetPasswordToken = undefined;
        user.resetPasswordExpire = undefined;
        await user.save();

        res.json({ success: true, message: 'Пароль успешно изменён' });
    } catch (error) {
        console.error('ResetPassword error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Send SMS verification code
// @route   POST /api/auth/send-sms-code
// @access  Private
exports.sendSMSCode = async (req, res) => {
    try {
        const { phoneNumber } = req.body;

        if (!validatePhoneNumber(phoneNumber)) {
            return res.status(400).json({ message: 'Неверный формат номера телефона. Используйте формат: +77001234567' });
        }

        const user = await User.findById(req.user.id).select('+phoneVerificationCode +phoneVerificationExpires');

        if (user.phoneVerified) {
            return res.status(400).json({ message: 'Телефон уже подтверждён' });
        }

        // Generate 6-digit code
        const code = generateVerificationCode();

        // Save HASHED code (security)
        user.phoneVerificationCode = crypto.createHash('sha256').update(code).digest('hex');
        user.phoneVerificationExpires = Date.now() + 5 * 60 * 1000; // 5 minutes
        user.phone = phoneNumber;
        await user.save();

        // Send SMS
        await sendVerificationSMS(phoneNumber, code);

        res.json({ success: true, message: 'Код отправлен на ваш телефон' });
    } catch (error) {
        console.error('SendSMSCode error:', error);
        res.status(500).json({ message: error.message || 'Ошибка отправки SMS' });
    }
};

// @desc    Verify SMS code
// @route   POST /api/auth/verify-sms-code
// @access  Private
exports.verifySMSCode = async (req, res) => {
    try {
        const { code } = req.body;

        if (!code || code.length !== 6) {
            return res.status(400).json({ message: 'Неверный формат кода' });
        }

        const user = await User.findById(req.user.id).select('+phoneVerificationCode +phoneVerificationExpires');

        if (!user.phoneVerificationCode || !user.phoneVerificationExpires) {
            return res.status(400).json({ message: 'Код не был отправлен' });
        }

        if (user.phoneVerificationExpires < Date.now()) {
            return res.status(400).json({ message: 'Код истёк. Запросите новый код' });
        }

        // Hash incoming code and compare
        const hashedCode = crypto.createHash('sha256').update(code).digest('hex');

        if (hashedCode !== user.phoneVerificationCode) {
            return res.status(400).json({ message: 'Неверный код' });
        }

        // Verify phone
        user.phoneVerified = true;
        user.phoneVerificationCode = undefined;
        user.phoneVerificationExpires = undefined;
        await user.save();

        res.json({
            success: true,
            message: 'Телефон успешно подтверждён',
            user: {
                _id: user.id,
                phone: user.phone,
                phoneVerified: user.phoneVerified
            }
        });
    } catch (error) {
        console.error('VerifySMSCode error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Get current user
// @route   GET /api/auth/me
// @access  Private
exports.getMe = async (req, res) => {
    try {
        const user = await User.findById(req.user.id);
        res.status(200).json(user);
    } catch (error) {
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Update user profile
// @route   PUT /api/auth/profile
// @access  Private
exports.updateProfile = async (req, res) => {
    try {
        const user = await User.findById(req.user.id);

        user.fullName = req.body.fullName || user.fullName;
        user.whatsapp = req.body.whatsapp !== undefined ? req.body.whatsapp : user.whatsapp;
        user.city = req.body.city !== undefined ? req.body.city : user.city;
        if (req.body.avatarUrl) user.avatarUrl = req.body.avatarUrl;

        const updatedUser = await user.save();

        res.json({
            success: true,
            user: updatedUser,
            token: generateToken(updatedUser._id, updatedUser.role)
        });
    } catch (error) {
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Upload avatar
// @route   POST /api/auth/upload-avatar
// @access  Private
exports.uploadAvatar = async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({ message: 'Файл не найден' });
        }

        const user = await User.findById(req.user.id);
        user.avatarUrl = req.file.path;
        await user.save();

        res.json({
            success: true,
            avatarUrl: req.file.path,
            user: {
                _id: user._id,
                avatarUrl: user.avatarUrl
            }
        });
    } catch (error) {
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Request profile verification
// @route   POST /api/auth/verify-request
// @access  Private
exports.verifyRequest = async (req, res) => {
    try {
        const { phone } = req.body;
        const user = await User.findById(req.user.id);

        if (user.verificationStatus === 'verified') {
            return res.status(400).json({ message: 'Профиль уже верифицирован' });
        }

        if (user.verificationStatus === 'pending') {
            return res.status(400).json({ message: 'Заявка уже на рассмотрении' });
        }

        user.verificationStatus = 'pending';
        if (phone) user.phone = phone; // Update phone if provided

        await user.save();

        res.json({
            success: true,
            message: 'Заявка на верификацию отправлена',
            user: {
                _id: user._id,
                verificationStatus: user.verificationStatus
            }
        });
    } catch (error) {
        console.error('Verify request error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};
