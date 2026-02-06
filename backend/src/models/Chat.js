const mongoose = require('mongoose');

const chatSchema = new mongoose.Schema({
    propertyId: {
        type: mongoose.Schema.ObjectId,
        ref: 'Property',
        required: true
    },
    landlordId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    tenantId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    lastMessage: {
        type: String,
        default: ''
    },
    updatedAt: {
        type: Date,
        default: Date.now
    }
});

chatSchema.index({ landlordId: 1, tenantId: 1, propertyId: 1 }, { unique: true });

module.exports = mongoose.model('Chat', chatSchema);
