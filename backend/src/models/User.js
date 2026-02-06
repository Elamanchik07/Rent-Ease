const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');

const userSchema = new mongoose.Schema({
    fullName: {
        type: String,
        required: [true, 'Please add a name']
    },
    email: {
        type: String,
        required: [true, 'Please add an email'],
        unique: true,
        match: [
            /^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,3})+$/,
            'Please add a valid email'
        ]
    },
    password: {
        type: String,
        required: [true, 'Please add a password'],
        minlength: 6,
        select: false
    },
    role: {
        type: String,
        enum: ['tenant', 'landlord'],
        default: 'tenant'
    },
    phone: {
        type: String,
        default: ''
    },
    phoneVerified: {
        type: Boolean,
        default: false
    },
    phoneVerificationCode: {
        type: String,
        select: false
    },
    phoneVerificationExpires: {
        type: Date,
        select: false
    },
    whatsapp: {
        type: String,
        default: ''
    },
    city: {
        type: String,
        default: ''
    },
    acceptedTerms: {
        type: Boolean,
        required: true,
        default: false
    },
    acceptedAt: {
        type: Date
    },
    acceptedPrivacyAt: {
        type: Date
    },
    acceptedIp: {
        type: String
    },
    avatarUrl: {
        type: String,
        default: ''
    },
    // Email Verification
    emailVerified: {
        type: Boolean,
        default: false
    },
    verificationToken: {
        type: String,
        select: false
    },
    verificationTokenExpire: {
        type: Date,
        select: false
    },
    // Password Reset
    resetPasswordToken: {
        type: String,
        select: false
    },
    resetPasswordExpire: {
        type: Date,
        select: false
    },
    // Verification Fields
    isVerifiedNumber: {
        type: Boolean,
        default: false
    },
    isVerifiedWhatsapp: {
        type: Boolean,
        default: false
    },
    verificationStatus: {
        type: String,
        enum: ['none', 'pending', 'verified', 'rejected'],
        default: 'none'
    },
    // Account Status
    isBlocked: {
        type: Boolean,
        default: false
    },
    blockedReason: {
        type: String
    },
    blockedAt: {
        type: Date
    },
    // Rating
    rating: {
        type: Number,
        default: 0
    },
    reviewsCount: {
        type: Number,
        default: 0
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

// Indexes
userSchema.index({ email: 1 });
userSchema.index({ phone: 1 });

// Encrypt password before saving
userSchema.pre('save', async function (next) {
    if (!this.isModified('password')) {
        return next();
    }
    const salt = await bcrypt.genSalt(10);
    this.password = await bcrypt.hash(this.password, salt);
    next();
});

// Match password
userSchema.methods.matchPassword = async function (enteredPassword) {
    return await bcrypt.compare(enteredPassword, this.password);
};

// Generate and hash email verification token
userSchema.methods.getVerificationToken = function () {
    // Generate token
    const verifyToken = crypto.randomBytes(20).toString('hex');

    // Hash and set to field
    this.verificationToken = crypto
        .createHash('sha256')
        .update(verifyToken)
        .digest('hex');

    // Set expire - 24 hours
    this.verificationTokenExpire = Date.now() + 24 * 60 * 60 * 1000;

    return verifyToken;
};

// Generate and hash password reset token
userSchema.methods.getResetPasswordToken = function () {
    // Generate token
    const resetToken = crypto.randomBytes(32).toString('hex');

    // Hash and set to field
    this.resetPasswordToken = crypto
        .createHash('sha256')
        .update(resetToken)
        .digest('hex');

    // Set expire - 10 minutes
    this.resetPasswordExpire = Date.now() + 10 * 60 * 1000;

    return resetToken;
};

module.exports = mongoose.model('User', userSchema);
