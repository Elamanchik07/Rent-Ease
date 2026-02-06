const Review = require('../models/Review');
const User = require('../models/User');

// @desc    Get reviews for a user (landlord)
// @route   GET /api/reviews/:userId
// @access  Public
exports.getReviews = async (req, res) => {
    try {
        const reviews = await Review.find({ targetUserId: req.params.userId })
            .populate('authorId', 'fullName avatar')
            .sort('-createdAt');

        res.status(200).json({ success: true, count: reviews.length, data: reviews });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Create a review
// @route   POST /api/reviews
// @access  Private
exports.createReview = async (req, res) => {
    try {
        const { targetUserId, propertyId, rating, comment } = req.body;

        if (req.user.id === targetUserId) {
            return res.status(400).json({ message: 'Cannot review yourself' });
        }

        // Check if review already exists
        const existingReview = await Review.findOne({
            authorId: req.user.id,
            targetUserId
        });

        if (existingReview) {
            return res.status(400).json({ message: 'You have already reviewed this user' });
        }

        const review = await Review.create({
            authorId: req.user.id,
            targetUserId,
            propertyId,
            rating,
            comment
        });

        res.status(201).json({ success: true, data: review });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};
