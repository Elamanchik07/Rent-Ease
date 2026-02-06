require('dotenv').config();
const http = require('http');
const express = require('express');
const app = require('./app');
const connectDB = require('./config/db');
const { initSocket } = require('./services/socketService');
const uploadRoutes = require('./routes/uploadRoutes');
const path = require('path');

const PORT = process.env.PORT || 5000;

// Connect to Database
connectDB().then(() => {
    const { seedAdmin } = require('./controllers/adminController');
    seedAdmin();
}).catch(err => {
    console.error('❌ Database Connection Error:', err.message);
});

// Create HTTP server
const server = http.createServer(app);

// Mount Upload Routes
app.use('/api/upload', uploadRoutes);

// Make uploads folder static
app.use('/uploads', express.static(path.join(__dirname, '/uploads')));

// Initialize Socket.IO
initSocket(server);

server.listen(PORT, () => {
    console.log(`Server running in ${process.env.NODE_ENV} mode on port ${PORT}`);
});
