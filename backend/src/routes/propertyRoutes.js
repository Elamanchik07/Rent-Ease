const express = require('express');
const router = express.Router();
const {
    getProperties,
    getProperty,
    createProperty,
    updateProperty,
    deleteProperty,
    getRecentlyViewed
} = require('../controllers/propertyController');

const { protect, authorize, optionalProtect } = require('../middleware/authMiddleware');

router.route('/')
    .get(getProperties)
    .post(protect, authorize('landlord', 'admin', 'tenant'), createProperty);

router.get('/history/viewed', protect, getRecentlyViewed);

router.route('/:id')
    .get(optionalProtect, getProperty)
    .put(protect, authorize('landlord', 'admin'), updateProperty)
    .delete(protect, authorize('landlord', 'admin'), deleteProperty);

module.exports = router;
