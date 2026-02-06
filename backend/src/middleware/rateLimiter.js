const rateLimit = require('express-rate-limit');

// General API limiter
exports.apiLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 100, // Limit each IP to 100 requests per windowMs
    message: 'Слишком много запросов, попробуйте позже'
});

// Password reset limiter - STRICT
exports.passwordResetLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 3, // Only 3 requests per 15 minutes
    skipSuccessfulRequests: true,
    message: 'Слишком много попыток сброса пароля. Попробуйте через 15 минут'
});

// SMS limiter - STRICT (expensive)
exports.smsLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 3,
    skipSuccessfulRequests: true,
    message: 'Слишком много попыток отправки SMS. Попробуйте через 15 минут'
});

// Upload limiter
exports.uploadLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 10,
    message: 'Слишком много загрузок. Попробуйте позже'
});
