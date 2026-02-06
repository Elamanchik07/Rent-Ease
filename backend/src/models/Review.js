const mongoose = require('mongoose');

const reviewSchema = new mongoose.Schema({
    authorId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    targetUserId: { // The landlord being reviewed
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    propertyId: { // Optional, if related to a specific property
        type: mongoose.Schema.ObjectId,
        ref: 'Property'
    },
    rating: {
        type: Number,
        required: [true, 'Please add a rating between 1 and 5'],
        min: 1,
        max: 5
    },
    comment: {
        type: String,
        required: [true, 'Please add a comment']
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

// Prevent user from reviewing the same landlord multiple times (optional, good for MVP)
// reviewSchema.index({ authorId: 1, targetUserId: 1 }, { unique: true });

// Static method to calculate avg rating
reviewSchema.statics.getAverageRating = async function (targetUserId) {
    const obj = await this.aggregate([
        {
            $match: { targetUserId: targetUserId }
        },
        {
            $group: {
                _id: '$targetUserId',
                averageRating: { $avg: '$rating' },
                count: { $sum: 1 }
            }
        }
    ]);

    try {
        if (obj[0]) {
            await this.model('User').findByIdAndUpdate(targetUserId, {
                rating: obj[0].averageRating.toFixed(1),
                reviewsCount: obj[0].count
            });
        } else {
            await this.model('User').findByIdAndUpdate(targetUserId, {
                rating: 0,
                reviewsCount: 0
            });
        }
    } catch (err) {
        console.error(err);
    }
};

// Call getAverageRating after save
reviewSchema.post('save', function () {
    this.constructor.getAverageRating(this.targetUserId);
});

// Call getAverageRating before remove
reviewSchema.pre('remove', function () {
    this.constructor.getAverageRating(this.targetUserId);
});

module.exports = mongoose.model('Review', reviewSchema);
