const Admin = require('../models/Admin');
const User = require('../models/User');
const Property = require('../models/Property');
const Chat = require('../models/Chat');
const jwt = require('jsonwebtoken');

// Generate JWT for admin
const generateAdminToken = (adminId) => {
    return jwt.sign({ adminId, role: 'admin' }, process.env.JWT_SECRET, {
        expiresIn: '1d',
    });
};

// @desc    Admin login (SEPARATE from user login)
// @route   POST /api/admin/login
// @access  Public
exports.adminLogin = async (req, res) => {
    try {
        const { email, password } = req.body;

        const admin = await Admin.findOne({ email }).select('+password');

        if (!admin) {
            return res.status(401).json({ message: 'Неверные учетные данные' });
        }

        // Check if account is locked
        if (admin.isLocked()) {
            return res.status(423).json({
                message: 'Аккаунт заблокирован из-за множественных неудачных попыток входа. Попробуйте позже.'
            });
        }

        // Check password
        const isMatch = await admin.matchPassword(password);

        if (!isMatch) {
            await admin.incLoginAttempts();
            return res.status(401).json({ message: 'Неверные учетные данные' });
        }

        // Reset login attempts on successful login
        await admin.resetLoginAttempts();

        res.json({
            success: true,
            admin: {
                _id: admin._id,
                fullName: admin.fullName,
                email: admin.email,
                role: admin.role
            },
            token: generateAdminToken(admin._id),
        });
    } catch (error) {
        console.error('Admin login error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Get all users
// @route   GET /api/admin/users
// @access  Private (Admin)
exports.getUsers = async (req, res) => {
    try {
        const { search, role, verificationStatus, isBlocked, page = 1, limit = 20 } = req.query;

        const query = {};

        if (search) {
            query.$or = [
                { fullName: { $regex: search, $options: 'i' } },
                { email: { $regex: search, $options: 'i' } },
                { phone: { $regex: search, $options: 'i' } }
            ];
        }

        if (role) query.role = role;
        if (verificationStatus) query.verificationStatus = verificationStatus;
        if (isBlocked !== undefined) query.isBlocked = isBlocked === 'true';

        const users = await User.find(query)
            .select('-password')
            .sort('-createdAt')
            .limit(limit * 1)
            .skip((page - 1) * limit);

        const count = await User.countDocuments(query);

        res.json({
            users,
            totalPages: Math.ceil(count / limit),
            currentPage: page,
            total: count
        });
    } catch (error) {
        console.error('Get users error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Block/Unblock user
// @route   PUT /api/admin/users/:id/block
// @access  Private (Admin)
exports.blockUser = async (req, res) => {
    try {
        const { reason, unblock } = req.body;

        const user = await User.findById(req.params.id);

        if (!user) {
            return res.status(404).json({ message: 'Пользователь не найден' });
        }

        if (unblock) {
            user.isBlocked = false;
            user.blockedReason = undefined;
            user.blockedAt = undefined;
        } else {
            user.isBlocked = true;
            user.blockedReason = reason || 'Нарушение правил платформы';
            user.blockedAt = Date.now();
        }

        await user.save();

        res.json({ success: true, user });
    } catch (error) {
        console.error('Block user error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Verify/Reject user
// @route   PUT /api/admin/users/:id/verify
// @access  Private (Admin)
exports.verifyUserByAdmin = async (req, res) => {
    try {
        const { status } = req.body; // 'verified' or 'rejected'

        if (!['verified', 'rejected'].includes(status)) {
            return res.status(400).json({ message: 'Неверный статус' });
        }

        const user = await User.findById(req.params.id);

        if (!user) {
            return res.status(404).json({ message: 'Пользователь не найден' });
        }

        user.verificationStatus = status;
        if (status === 'verified') {
            user.isVerifiedNumber = true;
            user.isVerifiedWhatsapp = true;
        }

        await user.save();

        res.json({ success: true, user });
    } catch (error) {
        console.error('Verify user error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Delete user
// @route   DELETE /api/admin/users/:id
// @access  Private (Admin)
exports.deleteUser = async (req, res) => {
    try {
        const user = await User.findById(req.params.id);

        if (!user) {
            return res.status(404).json({ message: 'Пользователь не найден' });
        }

        await user.deleteOne();

        res.json({ success: true, message: 'Пользователь удален' });
    } catch (error) {
        console.error('Delete user error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Get all properties
// @route   GET /api/admin/properties
// @access  Private (Admin)
exports.getProperties = async (req, res) => {
    try {
        const { status, search, page = 1, limit = 20 } = req.query;

        const query = {};

        if (status) query.status = status;
        if (search) {
            query.$or = [
                { title: { $regex: search, $options: 'i' } },
                { city: { $regex: search, $options: 'i' } },
                { address: { $regex: search, $options: 'i' } }
            ];
        }

        const properties = await Property.find(query)
            .populate('ownerId', 'fullName email phone')
            .sort('-createdAt')
            .limit(limit * 1)
            .skip((page - 1) * limit);

        const count = await Property.countDocuments(query);

        res.json({
            properties,
            totalPages: Math.ceil(count / limit),
            currentPage: page,
            total: count
        });
    } catch (error) {
        console.error('Get properties error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Update property status
// @route   PUT /api/admin/properties/:id/status
// @access  Private (Admin)
exports.updatePropertyStatus = async (req, res) => {
    try {
        const { status } = req.body; // 'active', 'blocked', 'rented', 'pending', 'rejected'

        const property = await Property.findById(req.params.id);

        if (!property) {
            return res.status(404).json({ message: 'Объявление не найдено' });
        }

        property.status = status;
        await property.save();

        res.json({ success: true, property });
    } catch (error) {
        console.error('Update property status error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Delete property
// @route   DELETE /api/admin/properties/:id
// @access  Private (Admin)
exports.deleteProperty = async (req, res) => {
    try {
        const property = await Property.findById(req.params.id);

        if (!property) {
            return res.status(404).json({ message: 'Объявление не найдено' });
        }

        await property.deleteOne();

        res.json({ success: true, message: 'Объявление удалено' });
    } catch (error) {
        console.error('Delete property error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Get dashboard statistics
// @route   GET /api/admin/stats
// @access  Private (Admin)
exports.getStats = async (req, res) => {
    try {
        const totalUsers = await User.countDocuments();
        const totalProperties = await Property.countDocuments();
        const totalChats = await Chat.countDocuments();
        const activeProperties = await Property.countDocuments({ status: 'active' });
        const pendingProperties = await Property.countDocuments({ status: 'pending' });
        const verifiedUsers = await User.countDocuments({ verificationStatus: 'verified' });
        const blockedUsers = await User.countDocuments({ isBlocked: true });

        // Recent activity
        const recentUsers = await User.find().sort('-createdAt').limit(5).select('fullName email createdAt');
        const recentProperties = await Property.find().sort('-createdAt').limit(5).populate('ownerId', 'fullName');

        res.json({
            stats: {
                totalUsers,
                totalProperties,
                totalChats,
                activeProperties,
                pendingProperties,
                verifiedUsers,
                blockedUsers
            },
            recentUsers,
            recentProperties
        });
    } catch (error) {
        console.error('Get stats error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Get all chats (for admin review)
// @route   GET /api/admin/chats
// @access  Private (Admin)
exports.getChats = async (req, res) => {
    try {
        const { page = 1, limit = 20 } = req.query;

        const chats = await Chat.find()
            .populate('user1Id user2Id propertyId')
            .sort('-updatedAt')
            .limit(limit * 1)
            .skip((page - 1) * limit);

        const count = await Chat.countDocuments();

        res.json({
            chats,
            totalPages: Math.ceil(count / limit),
            currentPage: page,
            total: count
        });
    } catch (error) {
        console.error('Get chats error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// @desc    Delete chat
// @route   DELETE /api/admin/chats/:id
// @access  Private (Admin)
exports.deleteChat = async (req, res) => {
    try {
        const chat = await Chat.findById(req.params.id);

        if (!chat) {
            return res.status(404).json({ message: 'Чат не найден' });
        }

        await chat.deleteOne();

        res.json({ success: true, message: 'Чат удален' });
    } catch (error) {
        console.error('Delete chat error:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
};

// Seed initial admin
exports.seedAdmin = async () => {
    try {
        const adminEmail = process.env.ADMIN_EMAIL || 'admin@renteasy.com';
        const adminExists = await Admin.findOne({ email: adminEmail });

        if (!adminExists) {
            await Admin.create({
                fullName: process.env.ADMIN_NAME || 'Super Admin',
                email: adminEmail,
                password: process.env.ADMIN_PASSWORD || 'admin123456',
                role: 'superadmin'
            });
            console.log(`✅ Admin user seeded: ${adminEmail}`);
        }
    } catch (error) {
        console.error('Error seeding admin:', error);
    }
};
