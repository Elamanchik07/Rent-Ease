const express = require('express');
const router = express.Router();
const { getLandlordStats } = require('../controllers/statsController');
const { protect, authorize } = require('../middleware/authMiddleware');

router.get('/landlord', protect, authorize('landlord', 'admin'), getLandlordStats);

module.exports = router;
