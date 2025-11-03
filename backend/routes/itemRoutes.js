const express = require('express');
const router = express.Router();
const Item = require('../models/item');
const History = require('../models/history');
const auth = require('../middleware/auth');
const mongoose = require('mongoose');

// Error handling wrapper
const asyncHandler = fn => (req, res, next) => 
  Promise.resolve(fn(req, res, next)).catch(next);

// Apply auth middleware to all routes
router.use(auth);

// Create Item
router.post('/', asyncHandler(async (req, res) => {
  const { name, category, quantity, price } = req.body;
  
  if (!name || !category || quantity === undefined || price === undefined) {
    return res.status(400).json({ 
      success: false,
      error: 'Missing required fields' 
    });
  }

  const item = await Item.create({
    name,
    category,
    quantity,
    price,
    userId: req.userData.userId
  });

  await History.create({
    action: 'CREATE',
    itemId: item._id,
    name: item.name,
    category: item.category,
    quantity: item.quantity,
    price: item.price,
    userId: req.userData.userId
  });

  res.status(201).json({
    success: true,
    item
  });
}));

// Get All Items
router.get('/', asyncHandler(async (req, res) => {
  const items = await Item.find({ userId: req.userData.userId });
  res.json({
    success: true,
    items
  });
}));

// Update Item
router.put('/:id', asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { name, category, quantity, price } = req.body;

  if (!mongoose.Types.ObjectId.isValid(id)) {
    return res.status(400).json({ 
      success: false,
      error: 'Invalid item ID' 
    });
  }

  const oldItem = await Item.findOne({ 
    _id: id,
    userId: req.userData.userId 
  });

  if (!oldItem) {
    return res.status(404).json({ 
      success: false,
      error: 'Item not found or not owned by user' 
    });
  }

  const updatedItem = await Item.findOneAndUpdate(
    { _id: id, userId: req.userData.userId },
    { name, category, quantity, price },
    { new: true, runValidators: true }
  );

  await History.create({
    action: 'UPDATE',
    itemId: updatedItem._id,
    name: updatedItem.name,
    category: updatedItem.category,
    quantity: updatedItem.quantity,
    price: updatedItem.price,
    userId: req.userData.userId,
    changes: {
      name: oldItem.name !== updatedItem.name ? 
        { old: oldItem.name, new: updatedItem.name } : undefined,
      category: oldItem.category !== updatedItem.category ? 
        { old: oldItem.category, new: updatedItem.category } : undefined,
      quantity: oldItem.quantity !== updatedItem.quantity ? 
        { old: oldItem.quantity, new: updatedItem.quantity } : undefined,
      price: oldItem.price !== updatedItem.price ? 
        { old: oldItem.price, new: updatedItem.price } : undefined
    }
  });

  res.json({
    success: true,
    item: updatedItem
  });
}));

// Delete Item
router.delete('/:id', asyncHandler(async (req, res) => {
  const { id } = req.params;

  if (!mongoose.Types.ObjectId.isValid(id)) {
    return res.status(400).json({ 
      success: false,
      error: 'Invalid item ID' 
    });
  }

  const item = await Item.findOneAndDelete({ 
    _id: id,
    userId: req.userData.userId 
  });

  if (!item) {
    return res.status(404).json({ 
      success: false,
      error: 'Item not found or not owned by user' 
    });
  }

  await History.create({
    action: 'DELETE',
    itemId: item._id,
    name: item.name,
    category: item.category,
    quantity: item.quantity,
    price: item.price,
    userId: req.userData.userId
  });

  res.json({
    success: true,
    message: 'Item deleted successfully'
  });
}));

module.exports = router;