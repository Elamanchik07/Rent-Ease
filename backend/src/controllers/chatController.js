const Chat = require('../models/Chat');
const Message = require('../models/Message');
const { getIo } = require('../services/socketService');
const Property = require('../models/Property');

// @desc    Create or get a chat
// @route   POST /api/chats
// @access  Private
exports.createChat = async (req, res) => {
    try {
        const { propertyId } = req.body;
        const tenantId = req.user.id;

        // Validate propertyId
        if (!propertyId) {
            return res.status(400).json({ message: 'Property ID обязателен' });
        }

        // Check if property exists
        const property = await Property.findById(propertyId);
        if (!property) {
            return res.status(404).json({ message: 'Объявление не найдено' });
        }

        // Check if property is active
        if (property.status !== 'active') {
            return res.status(400).json({ message: 'Это объявление недоступно' });
        }

        const landlordId = property.ownerId;

        // Prevent user from chatting with themselves
        if (landlordId.toString() === tenantId) {
            return res.status(400).json({ message: 'Вы не можете начать чат со своим объявлением' });
        }

        // Check if chat already exists - with upsert to prevent race conditions
        let chat = await Chat.findOneAndUpdate(
            {
                propertyId,
                tenantId,
                landlordId
            },
            {
                $setOnInsert: {
                    propertyId,
                    tenantId,
                    landlordId,
                    lastMessage: 'Чат начат',
                    updatedAt: Date.now()
                }
            },
            {
                new: true,
                upsert: true,
                setDefaultsOnInsert: true
            }
        ).populate('tenantId', 'fullName email phone')
            .populate('landlordId', 'fullName email phone')
            .populate('propertyId', 'title images price city address');

        res.status(201).json(chat);
    } catch (error) {
        console.error('Error creating chat:', error);
        if (error.name === 'CastError') {
            return res.status(400).json({ message: 'Неправильный формат Property ID' });
        }
        res.status(500).json({ message: 'Ошибка сервера при создании чата' });
    }
};

// @desc    Get user chats
// @route   GET /api/chats
// @access  Private
exports.getChats = async (req, res) => {
    try {
        let query = {};
        if (req.user.role === 'tenant') {
            query = { tenantId: req.user.id };
        } else {
            query = { landlordId: req.user.id };
        }

        const chats = await Chat.find(query)
            .populate('tenantId', 'fullName email')
            .populate('landlordId', 'fullName email')
            .populate('propertyId', 'title')
            .sort({ updatedAt: -1 });

        res.status(200).json(chats);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Get messages for a chat
// @route   GET /api/chats/:chatId/messages
// @access  Private
exports.getMessages = async (req, res) => {
    try {
        const messages = await Message.find({ chatId: req.params.chatId })
            .populate('senderId', 'fullName avatar')
            .sort({ createdAt: 1 });

        res.status(200).json(messages);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Send a message
// @route   POST /api/chats/:chatId/messages
// @access  Private
exports.sendMessage = async (req, res) => {
    try {
        const { text } = req.body;
        const { chatId } = req.params;
        const senderId = req.user.id;

        // Validate message text
        if (!text || text.trim() === '') {
            return res.status(400).json({ message: 'Сообщение не может быть пустым' });
        }

        // Validate chat exists
        const chat = await Chat.findById(chatId);
        if (!chat) {
            return res.status(404).json({ message: 'Чат не найден' });
        }

        // Verify participant
        if (chat.tenantId.toString() !== senderId && chat.landlordId.toString() !== senderId) {
            return res.status(403).json({ message: 'Вы не участник этого чата' });
        }

        // Create message
        const message = await Message.create({
            chatId,
            senderId,
            text: text.trim()
        });

        // Populate sender info for response
        await message.populate('senderId', 'fullName');

        // Update chat last message and timestamp
        chat.lastMessage = text.trim();
        chat.updatedAt = Date.now();
        await chat.save();

        // Emit via Socket.io to all participants in this chat room
        try {
            const io = getIo();
            io.to(chatId).emit('receive_message', message);
        } catch (socketError) {
            console.error('Socket emit failed:', socketError);
            // Continue anyway - message was saved to DB
        }

        res.status(201).json(message);
    } catch (error) {
        console.error('Error sending message:', error);
        res.status(500).json({ message: 'Ошибка при отправке сообщения' });
    }
};

// @desc    Mark messages as read
// @route   PUT /api/chats/:chatId/read
// @access  Private
exports.markAsRead = async (req, res) => {
    try {
        const { chatId } = req.params;
        const userId = req.user.id;

        await Message.updateMany(
            { chatId, senderId: { $ne: userId }, status: { $ne: 'seen' } },
            { $set: { status: 'seen', isRead: true } }
        );

        try {
            const { getIo } = require('../services/socketService');
            const io = getIo();
            io.to(chatId).emit('messages_seen', { chatId, userId });
        } catch (err) {
            console.error('Socket emit error:', err);
        }

        res.status(200).json({ success: true });
    } catch (error) {
        console.error('Error marking as read:', error);
        res.status(500).json({ message: 'Server Error' });
    }
};
