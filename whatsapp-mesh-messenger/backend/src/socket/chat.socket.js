const jwt = require('jsonwebtoken');
const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret-change-in-production';

module.exports = (io) => {
  io.use((socket, next) => {
    const token = socket.handshake.auth?.token;
    if (!token) return next(new Error('auth required'));
    try {
      socket.user = jwt.verify(token, JWT_SECRET);
      next();
    } catch {
      next(new Error('invalid token'));
    }
  });

  io.on('connection', (socket) => {
    console.log('User connected:', socket.user.username);

    socket.on('join_conversation', (conversationId) => {
      socket.join(`conv:${conversationId}`);
    });

    socket.on('send_message', (payload) => {
      const { conversationId, encryptedContent, messageType, deliveryMode } = payload;
      const msg = {
        id: payload.id,
        conversationId,
        senderId: socket.user.userId,
        encryptedContent,
        messageType: messageType || 'text',
        deliveryMode: deliveryMode || 'internet',
        createdAt: new Date().toISOString(),
        status: 'sent',
      };
      io.to(`conv:${conversationId}`).emit('new_message', msg);
    });

    socket.on('message_read', ({ conversationId, messageId }) => {
      io.to(`conv:${conversationId}`).emit('message_read_receipt', { messageId, readerId: socket.user.userId });
    });

    socket.on('typing', ({ conversationId, isTyping }) => {
      socket.to(`conv:${conversationId}`).emit('typing_indicator', { userId: socket.user.userId, isTyping });
    });

    socket.on('disconnect', () => {
      console.log('User disconnected:', socket.user.username);
    });
  });
};