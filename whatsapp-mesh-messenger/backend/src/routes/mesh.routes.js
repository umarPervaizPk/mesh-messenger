const router = require('express').Router();
const authMiddleware = require('../middleware/auth.middleware').authMiddleware;
const { sendPacket, getPendingPackets } = require('../controllers/mesh.controller');

router.post('/packet', authMiddleware, sendPacket);
router.get('/pending', authMiddleware, getPendingPackets);

module.exports = router;