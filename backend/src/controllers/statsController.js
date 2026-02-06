const Property = require('../models/Property');
const Chat = require('../models/Chat');
const ViewHistory = require('../models/ViewHistory');
const mongoose = require('mongoose');

// @desc    Get landlord statistics
// @route   GET /api/stats/landlord
// @access  Private (Landlord)
exports.getLandlordStats = async (req, res) => {
    try {
        // 1. Get all properties owned by user
        const properties = await Property.find({ ownerId: req.user.id });
        const propertyIds = properties.map(p => p._id);

        if (properties.length === 0) {
            return res.status(200).json({
                success: true,
                data: {
                    totalViews: 0,
                    totalFavorites: 0,
                    totalChats: 0,
                    propertiesCount: 0,
                    viewsHistory: []
                }
            });
        }

        // 2. Aggregate Totals
        const totalViews = properties.reduce((acc, p) => acc + (p.viewsCount || 0), 0);
        const totalFavorites = properties.reduce((acc, p) => acc + (p.favoritesCount || 0), 0);

        // 3. Count Chats (where user is landlord)
        const totalChats = await Chat.countDocuments({ landlordId: req.user.id });

        // 4. Get View Dynamics (last 30 days)
        const dateLimit = new Date();
        dateLimit.setDate(dateLimit.getDate() - 30);

        const viewsHistory = await ViewHistory.aggregate([
            {
                $match: {
                    propertyId: { $in: propertyIds },
                    viewedAt: { $gte: dateLimit }
                }
            },
            {
                $group: {
                    _id: { $dateToString: { format: "%Y-%m-%d", date: "$viewedAt" } },
                    count: { $sum: 1 }
                }
            },
            { $sort: { _id: 1 } }
        ]);

        res.status(200).json({
            success: true,
            data: {
                totalViews,
                totalFavorites,
                totalChats,
                propertiesCount: properties.length,
                viewsHistory
            }
        });

    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};
