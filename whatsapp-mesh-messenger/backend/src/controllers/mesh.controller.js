const mesh = require('../services/mesh.service');

exports.sendPacket = async (req, res) => {
  try {
    const { recipientUsername, encryptedPayload, ttl } = req.body;
    const packet = mesh.createPacket(req.user.username, recipientUsername, encryptedPayload, ttl || 10);
    await mesh.storePacket(packet);
    res.status(201).json({ packetId: packet.packetId, expiresAt: packet.expiresAt });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.getPendingPackets = async (req, res) => {
  try {
    const packets = await mesh.getPendingPacketsForUser(req.user.username);
    res.json({ packets });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};