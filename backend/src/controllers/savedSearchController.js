const SavedSearch = require('../models/SavedSearch');

// @desc    Get all saved searches for user
// @route   GET /api/saved-searches
// @access  Private
exports.getSavedSearches = async (req, res) => {
    try {
        const searches = await SavedSearch.find({ userId: req.user.id }).sort('-createdAt');
        res.status(200).json({ success: true, count: searches.length, data: searches });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Create saved search
// @route   POST /api/saved-searches
// @access  Private
exports.createSavedSearch = async (req, res) => {
    try {
        const { name, filters, notify } = req.body;

        if (!name || !filters) {
            return res.status(400).json({ message: 'Name and filters are required' });
        }

        const savedSearch = await SavedSearch.create({
            userId: req.user.id,
            name,
            filters,
            notify: notify || true
        });

        res.status(201).json({ success: true, data: savedSearch });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Delete saved search
// @route   DELETE /api/saved-searches/:id
// @access  Private
exports.deleteSavedSearch = async (req, res) => {
    try {
        const search = await SavedSearch.findById(req.params.id);

        if (!search) {
            return res.status(404).json({ message: 'Saved search not found' });
        }

        // Make sure user owns the search
        if (search.userId.toString() !== req.user.id) {
            return res.status(401).json({ message: 'Not authorized' });
        }

        await search.deleteOne();

        res.status(200).json({ success: true, data: {} });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};
