const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: "*", // Allow all origins for the prototype
    methods: ["GET", "POST"]
  }
});

app.use(cors());
app.use(express.json());

// In-memory store for pending requests
// Format: { requestId: { status: 'pending', expiresAt: <timestamp>, socketId: <web-client-socket-id> } }
const pendingRequests = {};

// Constant for timeout duration (60 seconds)
const TIMEOUT_MS = 60 * 1000;

// Simple login endpoint
app.post('/api/login', (req, res) => {
  const { username, password } = req.body;

  if (username === 'admin' && password === 'admin') {
    const requestId = uuidv4();
    const expiresAt = Date.now() + TIMEOUT_MS;
    
    pendingRequests[requestId] = {
      status: 'pending',
      expiresAt: expiresAt,
      socketId: null // Will be set when web client joins via socket
    };

    // Broadcast to mobile app that a login was requested
    io.emit('login_requested', { requestId, expiresAt });

    res.json({ success: true, requestId, expiresAt });
  } else {
    res.status(401).json({ success: false, message: 'Invalid credentials' });
  }
});

// Socket.io connection handling
io.on('connection', (socket) => {
  console.log('A user connected:', socket.id);

  // Web client connects and listens to its specific request
  socket.on('join_request', (data) => {
    const { requestId } = data;
    if (pendingRequests[requestId]) {
      pendingRequests[requestId].socketId = socket.id;
      socket.join(requestId); // Web client joins a room specific to this request
      console.log(`Web client ${socket.id} joined request ${requestId}`);
    }
  });

  // Mobile app approves the request
  socket.on('approve_login', (data) => {
    const { requestId } = data;
    if (pendingRequests[requestId] && pendingRequests[requestId].status === 'pending') {
      // Ensure the request hasn't expired
      if (Date.now() <= pendingRequests[requestId].expiresAt) {
        pendingRequests[requestId].status = 'approved';
        io.to(requestId).emit('login_approved', { requestId });
        console.log(`Request ${requestId} approved by mobile app`);
      } else {
        io.to(requestId).emit('login_expired', { requestId });
      }
    }
  });

  // Mobile app rejects the request
  socket.on('reject_login', (data) => {
    const { requestId } = data;
    if (pendingRequests[requestId] && pendingRequests[requestId].status === 'pending') {
      if (Date.now() <= pendingRequests[requestId].expiresAt) {
        pendingRequests[requestId].status = 'rejected';
        io.to(requestId).emit('login_rejected', { requestId });
        console.log(`Request ${requestId} rejected by mobile app`);
      }
    }
  });

  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });
});

// periodic cleanup of expired requests and timer sync
setInterval(() => {
  const now = Date.now();
  for (const requestId in pendingRequests) {
    if (pendingRequests[requestId].status === 'pending') {
      const timeRemaining = pendingRequests[requestId].expiresAt - now;
      if (timeRemaining <= 0) {
        pendingRequests[requestId].status = 'expired';
        // Notify clients
        io.emit('login_expired', { requestId });
        console.log(`Request ${requestId} expired`);
      } else {
        const secondsRemaining = Math.max(0, Math.ceil(timeRemaining / 1000));
        io.emit('timer_tick', { requestId, secondsRemaining });
      }
    }
  }
}, 1000); // Check every 1 second

const PORT = 3000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`Server listening on port ${PORT}`);
});
