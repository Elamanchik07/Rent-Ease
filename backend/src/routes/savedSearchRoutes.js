const express = require('express');
const router = express.Router();
const { getSavedSearches, createSavedSearch, deleteSavedSearch } = require('../controllers/savedSearchController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect);

router.route('/')
    .get(getSavedSearches)
    .post(createSavedSearch);

router.route('/:id')
    .delete(deleteSavedSearch);

module.exports = router;
