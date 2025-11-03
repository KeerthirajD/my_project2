const express = require('express');
const router = express.Router();
const History = require('../models/history');
const auth = require('../middleware/auth');
const mongoose = require('mongoose');

// Apply auth middleware to all routes
router.use(auth);

// Get User History
router.get('/', async (req, res) => {
  try {
    const { action, limit = 50, sort = '-createdAt' } = req.query;
    const query = { userId: req.userData.userId };

    if (action) {
      query.action = action.toUpperCase();
    }

    const history = await History.find(query)
      .sort(sort)
      .limit(parseInt(limit))
      .populate('itemId', 'name category quantity price')
      .populate('userId', 'username');

    res.json({
      success: true,
      history
    });
  } catch (err) {
    console.error('History error:', err);
    res.status(500).json({
      success: false,
      error: 'Failed to fetch history'
    });
  }
});

module.exports = router;