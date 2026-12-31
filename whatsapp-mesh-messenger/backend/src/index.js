require('dotenv').config();
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const winston = require('winston');

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(winston.format.timestamp(), winston.format.json()),
  transports: [new winston.transports.Console()],
});

const app = express();
const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' }, transports: ['websocket', 'polling'] });

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(rateLimit({ windowMs: 60 * 1000, max: 200 }));

app.get('/health', (_, res) => res.json({ status: 'ok', uptime: process.uptime() }));

// Routes
const authRoutes = require('./routes/auth.routes');
const userRoutes = require('./routes/user.routes');
const chatRoutes = require('./routes/chat.routes');
const meshRoutes = require('./routes/mesh.routes');
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/chats', chatRoutes);
app.use('/api/mesh', meshRoutes);

// Socket.io
const chatSocket = require('./socket/chat.socket');
chatSocket(io);

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => logger.info(`Server running on port ${PORT}`));

module.exports = { app, server, io };