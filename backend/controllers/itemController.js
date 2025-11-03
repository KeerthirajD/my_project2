const Item = require('../models/item');
const History = require('../models/history');

// CREATE ITEM
exports.createItem = async (req, res) => {

  try {
    const { name, category, quantity, price, userId } = req.body;

    if (!userId) {
      return res.status(400).json({ message: "userId is required" });
    }

    const item = await Item.create({
      name,
      category,
      quantity,
      price,
      userId // store in Item too if schema has this field
    });

    const historyEntry = await History.create({
      action: "CREATE",
      itemId: item._id,
      name: item.name,
      category: item.category,
      quantity: item.quantity,
      price: item.price,
      userId: userId
    });
    console.log("History entry created:", historyEntry);
    res.status(201).json(item);
  } catch (err) {
    console.error("Create error:", err);
    res.status(400).json({ error: err.message });
  }
};

// DELETE ITEM
exports.deleteItem = async (req, res) => {
  console.log("DELETE request received, params:", req.params, "body:", req.body);

  try {
    const { userId } = req.body; // pass this from frontend

    const item = await Item.findByIdAndDelete(req.params.id);
    if (!item) return res.status(404).json({ error: "Item not found" });

    await History.create({
      action: "DELETE",
      itemId: item._id,
      name: item.name,
      category: item.category,
      quantity: item.quantity,
      price: item.price,
      userId: userId || item.userId // use provided or stored value
    });

    res.json({ message: "Item deleted" });
  } catch (err) {
    console.error("Delete error:", err.message);
    res.status(500).json({ error: err.message });
  }
};
exports.updateItem = async (req, res) => {
  try {
    const updatedItem = await Item.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true }
    );
    
    if (!updatedItem) {
      return res.status(404).json({ error: "Item not found" });
    }

    await History.create({
      action: "UPDATE",
      itemId: updatedItem._id,
      name: updatedItem.name,
      category: updatedItem.category,
      quantity: updatedItem.quantity,
      price: updatedItem.price,
      userId: req.body.userId || updatedItem.userId
    });

    res.status(200).json(updatedItem);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};