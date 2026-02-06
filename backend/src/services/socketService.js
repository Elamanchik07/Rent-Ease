const socketIo = require('socket.io');
const jwt = require('jsonwebtoken');
const Message = require('../models/Message');
const Chat = require('../models/Chat');

let io;

const initSocket = (server) => {
    io = socketIo(server, {
        cors: {
            origin: "*", // For production: specify actual client URLs
            methods: ["GET", "POST"]
        },
        pingTimeout: 60000,
        pingInterval: 25000,
        transports: ['websocket', 'polling']
    });

    // Authentication middleware
    io.use((socket, next) => {
        try {
            const token = socket.handshake.auth.token;

            if (!token) {
                console.log('❌ Socket connection rejected: No token provided');
                return next(new Error('Authentication error: No token'));
            }

            const decoded = jwt.verify(token, process.env.JWT_SECRET);
            socket.userId = decoded.userId; // Fixed: use userId from token
            socket.userRole = decoded.role;

            console.log(`✅ Socket authenticated for user: ${decoded.userId}`);
            next();
        } catch (err) {
            console.log('❌ Socket authentication failed:', err.message);
            next(new Error('Authentication error: Invalid token'));
        }
    });

    io.on('connection', (socket) => {
        console.log(`🔌 New client connected: ${socket.id} (User: ${socket.userId})`);

        // Join user's personal room for notifications
        socket.join(`user_${socket.userId}`);

        // Join a chat room
        socket.on('join_chat', (chatId) => {
            socket.join(chatId);
            console.log(`💬 User ${socket.userId} joined chat: ${chatId}`);

            // Acknowledge join
            socket.emit('joined_chat', { chatId, success: true });
        });

        // Leave a chat room
        socket.on('leave_chat', (chatId) => {
            socket.leave(chatId);
            console.log(`👋 User ${socket.userId} left chat: ${chatId}`);
        });

        // Send message with acknowledgment and deduplication
        socket.on('send_message', async (data, callback) => {
            try {
                const { chatId, text, clientMessageId } = data;

                // Check for duplicate
                if (clientMessageId) {
                    const existing = await Message.findOne({ clientMessageId });
                    if (existing) {
                        console.log(`⚠️ Duplicate message detected: ${clientMessageId}`);
                        return callback({ success: true, message: existing, duplicate: true });
                    }
                }

                // Create message
                const message = await Message.create({
                    chatId,
                    senderId: socket.userId,
                    text,
                    clientMessageId,
                    status: 'sent',
                    deliveredAt: new Date()
                });

                // Update chat's lastMessage
                await Chat.findByIdAndUpdate(chatId, {
                    lastMessage: text,
                    updatedAt: new Date()
                });

                // Populate sender info
                await message.populate('senderId', 'fullName avatarUrl');

                // Emit to all in chat room
                io.to(chatId).emit('new_message', message);

                // Send acknowledgment
                if (callback) {
                    callback({ success: true, message });
                }

                console.log(`📨 Message sent in chat ${chatId} by user ${socket.userId}`);
            } catch (error) {
                console.error('❌ Error sending message:', error);
                if (callback) {
                    callback({ success: false, error: error.message });
                }
            }
        });

        // Typing indicator
        socket.on('typing', ({ chatId }) => {
            socket.to(chatId).emit('user_typing', {
                chatId,
                userId: socket.userId
            });
        });

        // Stop typing indicator
        socket.on('stop_typing', ({ chatId }) => {
            socket.to(chatId).emit('user_stop_typing', {
                chatId,
                userId: socket.userId
            });
        });

        // Mark messages as read
        socket.on('mark_as_read', async ({ chatId, messageIds }, callback) => {
            try {
                await Message.updateMany(
                    { _id: { $in: messageIds }, isRead: false },
                    { isRead: true, readAt: new Date(), status: 'seen' }
                );

                socket.to(chatId).emit('messages_read', { chatId, messageIds, userId: socket.userId });

                if (callback) {
                    callback({ success: true });
                }
            } catch (error) {
                console.error('❌ Error marking messages as read:', error);
                if (callback) {
                    callback({ success: false, error: error.message });
                }
            }
        });

        // Handle disconnect
        socket.on('disconnect', (reason) => {
            console.log(`🔴 Client disconnected: ${socket.id} (Reason: ${reason})`);
        });

        // Handle reconnection
        socket.on('reconnect', (attemptNumber) => {
            console.log(`🔄 Client reconnected: ${socket.id} (Attempt: ${attemptNumber})`);
        });

        // Heartbeat/ping-pong for connection health
        socket.on('ping', () => {
            socket.emit('pong');
        });
    });

    console.log('✅ Socket.IO initialized with enhanced features');
};

const getIo = () => {
    if (!io) {
        throw new Error("Socket.io not initialized!");
    }
    return io;
};

// Helper to emit event to specific user
const emitToUser = (userId, event, data) => {
    if (io) {
        io.to(`user_${userId}`).emit(event, data);
    }
};

// Helper to emit event to chat room
const emitToChat = (chatId, event, data) => {
    if (io) {
        io.to(chatId).emit(event, data);
    }
};

module.exports = {
    initSocket,
    getIo,
    emitToUser,
    emitToChat
};
