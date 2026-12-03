require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const mongoose = require('mongoose');
const { connectDB } = require('./config/db');
const tasksRouter = require('./routes/tasks');
const progressRouter = require('./routes/progress');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

const uploadDir = path.resolve(process.cwd(), process.env.UPLOAD_DIR || 'uploads');
app.use('/uploads', express.static(uploadDir));

app.get('/api/health', (_req, res) => {
  const dbReady = mongoose.connection.readyState === 1;
  res.status(dbReady ? 200 : 503).json({
    success: dbReady,
    service: 'studytrack-backend',
    mongodb: dbReady ? 'connected' : 'disconnected',
    timestamp: new Date().toISOString(),
  });
});

app.use('/api/tasks', tasksRouter);
app.use('/api/progress', progressRouter);

app.use((err, _req, res, _next) => {
  console.error(err);
  if (err.name === 'CastError') {
    return res.status(400).json({ success: false, message: 'Format ID tidak valid' });
  }
  if (err.name === 'ValidationError') {
    return res.status(400).json({ success: false, message: err.message });
  }
  res.status(500).json({
    success: false,
    message: err.message || 'Terjadi kesalahan pada server lokal',
  });
});

connectDB()
  .then(() => {
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`StudyTrack API running on http://localhost:${PORT}`);
      console.log(`Android Emulator URL: http://10.0.2.2:${PORT}/api`);
    });
  })
  .catch((err) => {
    console.error('Failed to connect to MongoDB:', err.message);
    process.exit(1);
  });
