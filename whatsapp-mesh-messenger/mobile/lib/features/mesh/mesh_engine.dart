import 'dart:convert';
import 'dart:math';

/// Mesh routing engine.
/// Handles peer discovery, packet forwarding, TTL, deduplication,
/// and store-and-forward across multi-hop networks.
/// Intermediate nodes receive only encrypted payloads.
class MeshEngine {
  static const _maxHops = 10;
  static const _cacheExpirySeconds = 300;

  final _forwardingCache = <String, List<_CachedPacket>>{};
  final _seenPackets = <String, bool>{};
  final _peers = <MeshPeer>[];

  /// Discover nearby peers via BLE/Wi-Fi Direct (platform-specific implementation).
  Future<List<MeshPeer>> discoverPeers() async {
    // In production: use flutter_blue_plus / nearby_connections.
    // Placeholder returns simulated peers for demonstration.
    final rand = Random();
    return [
      MeshPeer(id: 'node-1', username: 'peer1', signalStrength: 80 + rand.nextInt(20)),
      MeshPeer(id: 'node-2', username: 'peer2', signalStrength: 50 + rand.nextInt(30)),
      MeshPeer(id: 'node-3', username: 'peer3', signalStrength: 30 + rand.nextInt(20)),
    ];
  }

  /// Find the best route from sender to recipient using node links.
  /// Returns ordered path of node usernames.
  List<String> findRoute(String recipient, Map<String, List<String>> topology) {
    // BFS for shortest hop path
    if (topology[recipient]?.isEmpty ?? false) return [];
    final queue = <List<String>>[];
    // Start from a chosen origin node (in practice the sender)
    // Simplified: return the first available path to recipient
    final visited = <String>{};
    final queueNodes = <List<String>>[[]];
    while (queueNodes.isNotEmpty) {
      final path = queueNodes.removeAt(0);
      final current = path.isEmpty ? null : path.last;
      if (current == recipient) return path;
      if (current != null && visited.contains(current)) continue;
      if (current != null) visited.add(current);
      final neighbors = topology[current] ?? [];
      for (final neighbor in neighbors) {
        if (neighbor == recipient || !visited.contains(neighbor)) {
          queueNodes.add([...path, neighbor]);
        }
      }
    }
    return [];
  }

  /// Forward an encrypted packet to the next hop.
  /// TTL decremented; packet is not logged with plaintext.
  EncryptedEnvelope? forward(EncryptedEnvelope envelope, String currentPeer) {
    if (envelope.ttl <= 1) return null;
    if (_seenPackets[envelope.packetId] == true) return null; // dedup
    _seenPackets[envelope.packetId] = true;

    final nextHop = envelope.packetId.isEmpty ? null : _chooseNextHop(envelope, currentPeer);
    if (nextHop == null) return null;

    return EncryptedEnvelope(
      packetId: envelope.packetId,
      senderUsername: envelope.senderUsername,
      recipientUsername: envelope.recipientUsername,
      encryptedPayload: envelope.encryptedPayload, // unchanged, encrypted end-to-end
      ttl: envelope.ttl - 1,
      hopCount: envelope.hopCount + 1,
      createdAt: envelope.createdAt,
    );
  }

  String? _chooseNextHop(EncryptedEnvelope envelope, String currentPeer) {
    // Pick peer with best signal strength excluding sender and current.
    if (_peers.isEmpty) return null;
    final candidates = _peers.where((p) => p.username != envelope.senderUsername).toList()
      ..sort((a, b) => b.signalStrength.compareTo(a.signalStrength));
    if (candidates.isEmpty) return null;
    return candidates.first.username;
  }

  /// Cache a packet so it can be retried if routing fails.
  void cachePacket(EncryptedEnvelope packet) {
    final list = _forwardingCache.putIfAbsent(packet.packetId, () => []);
    list.add(_CachedPacket(packet, DateTime.now().add(const Duration(seconds: _cacheExpirySeconds))));
  }

  /// Get cached packets that haven't expired.
  List<EncryptedEnvelope> getExpiredPackets() {
    final now = DateTime.now();
    final result = <EncryptedEnvelope>[];
    _forwardingCache.removeWhere((_, list) => list.removeWhere((c) => c.expiresAt.isBefore(now)));
    _forwardingCache.forEach((_, list) {
      result.addAll(list.map((c) => c.packet));
    });
    return result;
  }

  /// Encrypt message before placing in envelope.
  /// The mesh engine never decrypts; encryption is E2E between sender and recipient.
  String encryptForRecipient(String plaintext, List<int> recipientPublicKey) {
    // In production: use libsodium / Signal Protocol.
    // Placeholder: simple base64 of plaintext, to be replaced with real E2E crypto.
    return base64Url.encode(utf8.encode(plaintext));
  }

  String decryptFromRecipient(String ciphertext, List<int> recipientPrivateKey) {
    // In production: use private key to decrypt.
    // Placeholder: simple base64 decode, to be replaced with real E2E crypto.
    return utf8.decode(base64Url.decode(ciphertext));
  }

  /// Prune old entries from forwarding cache.
  void pruneCache() {
    final now = DateTime.now();
    _forwardingCache.removeWhere((_, list) =>
        list.length > 100 || list.any((c) => c.expiresAt.isBefore(now)));
  }
}

class MeshPeer {
  final String id;
  final String username;
  final int signalStrength;
  MeshPeer({required this.id, required this.username, required this.signalStrength});
}

class _CachedPacket {
  final EncryptedEnvelope packet;
  final DateTime expiresAt;
  _CachedPacket(this.packet, this.expiresAt);
}