const mongoose = require('mongoose');

const savedSearchSchema = new mongoose.Schema({
    userId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    name: {
        type: String,
        required: [true, 'Please add a name for this search'],
        trim: true
    },
    filters: {
        type: Object, // Store the filter query object
        required: true
    },
    notify: {
        type: Boolean,
        default: true
    },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('SavedSearch', savedSearchSchema);
