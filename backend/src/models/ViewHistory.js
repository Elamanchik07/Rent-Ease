const mongoose = require('mongoose');

const viewHistorySchema = new mongoose.Schema({
    userId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    propertyId: {
        type: mongoose.Schema.ObjectId,
        ref: 'Property',
        required: true
    },
    viewedAt: {
        type: Date,
        default: Date.now
    }
});

// Index for fast retrieval and auto-expiry (optional, e.g., 30 days)
viewHistorySchema.index({ userId: 1, viewedAt: -1 });

module.exports = mongoose.model('ViewHistory', viewHistorySchema);
