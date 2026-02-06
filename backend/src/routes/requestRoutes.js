const express = require('express');
const router = express.Router();
const {
    createRequest,
    getRequests,
    updateRequestStatus
} = require('../controllers/requestController');
const { protect, authorize } = require('../middleware/authMiddleware');

router.use(protect);

router.post('/', authorize('tenant'), createRequest);
router.get('/', getRequests);
router.put('/:id', authorize('landlord', 'admin'), updateRequestStatus);

module.exports = router;
