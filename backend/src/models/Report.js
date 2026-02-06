const mongoose = require('mongoose');

const reportSchema = new mongoose.Schema({
    reporterId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    targetId: { // Can be Property ID or User ID
        type: mongoose.Schema.ObjectId,
        required: true
    },
    targetModel: {
        type: String,
        required: true,
        enum: ['Property', 'User']
    },
    reason: {
        type: String,
        required: true,
        enum: ['fraud', 'spam', 'inappropriate', 'other']
    },
    comment: {
        type: String
    },
    status: {
        type: String,
        default: 'pending',
        enum: ['pending', 'resolved', 'dismissed']
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('Report', reportSchema);
