const { v4: uuidv4 } = require('uuid');
const pool = require('../config/db');

// Mesh packet format
function createPacket(sender, recipient, encryptedPayload, ttl = 10) {
  return {
    packetId: `pkt_${uuidv4()}`,
    sender,
    recipient,
    encryptedPayload,
    ttl,
    hopCount: 0,
    createdAt: Date.now(),
    expiresAt: Date.now() + ttl * 60 * 1000,
    signature: null,
  };
}

// Relay a packet: decrement TTL, increment hop count, prevent loops
function relayPacket(packet, visitedNodes = new Set()) {
  if (packet.ttl <= 0 || Date.now() > packet.expiresAt) return null;
  if (visitedNodes.has(packet.packetId)) return null; // loop prevention
  visitedNodes.add(packet.packetId);
  return {
    ...packet,
    ttl: packet.ttl - 1,
    hopCount: packet.hopCount + 1,
  };
}

async function storePacket(packet) {
  await pool.query(
    `INSERT INTO mesh_packets (packet_id, sender_username, recipient_username, encrypted_payload, ttl, expires_at)
     VALUES ($1, $2, $3, $4, $5, to_timestamp($6/1000.0))`,
    [packet.packetId, packet.sender, packet.recipient, packet.encryptedPayload, packet.ttl, packet.expiresAt]
  );
}

async function markDelivered(packetId) {
  await pool.query('UPDATE mesh_packets SET delivered = TRUE WHERE packet_id = $1', [packetId]);
}

async function getPendingPacketsForUser(username) {
  const res = await pool.query(
    'SELECT * FROM mesh_packets WHERE recipient_username = $1 AND delivered = FALSE AND expires_at > NOW()',
    [username]
  );
  return res.rows;
}

module.exports = { createPacket, relayPacket, storePacket, markDelivered, getPendingPacketsForUser };