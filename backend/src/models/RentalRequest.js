const mongoose = require('mongoose');

const rentalRequestSchema = new mongoose.Schema({
    propertyId: {
        type: mongoose.Schema.ObjectId,
        ref: 'Property',
        required: true
    },
    tenantId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    landlordId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    status: {
        type: String,
        enum: ['pending', 'approved', 'rejected'],
        default: 'pending'
    },
    message: { type: String }, // Optional initial message
    createdAt: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('RentalRequest', rentalRequestSchema);
