require('dotenv').config();
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

const app = express();

// ===== Config =====
const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/inventory';

// ===== Middleware =====
app.use(helmet());
app.use(
  cors({
    origin: "*",
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
  })
);
app.use(express.json());
app.use(morgan('dev'));

// ===== Database Connection =====
mongoose
  .connect(MONGO_URI)
  .then(() => console.log('MongoDB connected'))
  .catch((err) => console.error('MongoDB error:', err));

// ===== Routes =====
const userRoutes = require('./routes/userRoutes');
const itemRoutes = require('./routes/itemRoutes');
const historyRoutes = require('./routes/historyRoutes');

app.use('/api/v1/users', userRoutes);
app.use('/api/v1/items', itemRoutes);
app.use('/api/v1/history', historyRoutes);

// ===== Start Server =====
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Server running on http://localhost:${PORT}`));
