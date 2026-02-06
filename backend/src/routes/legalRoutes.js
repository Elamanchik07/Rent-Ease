const express = require('express');
const router = express.Router();
const fs = require('fs');
const path = require('path');

// @desc    Get privacy policy
// @route   GET /api/legal/privacy
// @access  Public
router.get('/privacy', (req, res) => {
    try {
        const filePath = path.join(__dirname, '../../public/legal/privacy.md');

        if (!fs.existsSync(filePath)) {
            return res.status(404).json({ message: 'Политика конфиденциальности не найдена' });
        }

        const content = fs.readFileSync(filePath, 'utf-8');
        res.status(200).json({ content });
    } catch (error) {
        console.error('Error reading privacy policy:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
});

// @desc    Get terms of service
// @route   GET /api/legal/terms
// @access  Public
router.get('/terms', (req, res) => {
    try {
        const filePath = path.join(__dirname, '../../public/legal/terms.md');

        if (!fs.existsSync(filePath)) {
            return res.status(404).json({ message: 'Условия использования не найдены' });
        }

        const content = fs.readFileSync(filePath, 'utf-8');
        res.status(200).json({ content });
    } catch (error) {
        console.error('Error reading terms:', error);
        res.status(500).json({ message: 'Ошибка сервера' });
    }
});

module.exports = router;
