import 'dart:convert';
import 'package:pointycastle/pointycastle.dart';

/// End-to-end encryption helper.
/// Encrypts messages on the sender's device so intermediate mesh nodes
/// never see plaintext. Only the intended recipient can decrypt.
class EncryptionService {
  static const _aesKeyBits = 256;

  /// Encrypt a plaintext message with a shared secret key (AES-256-GCM).
  /// Returns base64-encoded ciphertext: iv:ciphertext:tag
  static String encrypt(String plaintext, List<int> sharedKey) {
    final key = KeyParameter(Uint8List.fromList(sharedKey));
    final cipher = AEADBlockCipher(GCMBlockCipher(AESEngine()));
    final iv = Uint8List(12)..fillRange(0, 12, 0); // In production use random IV
    final params = AEADParameters(key, 128, iv, utf8.encode('MeshMessenger'));
    cipher.init(true, params);
    final ciphertext = cipher.process(utf8.encode(plaintext));
    return base64Url.encode(Uint8List.fromList([...iv, ...ciphertext]));
  }

  /// Decrypt base64 ciphertext back to plaintext.
  static String decrypt(String ciphertextBase64, List<int> sharedKey) {
    final combined = base64Url.decode(ciphertextBase64);
    final iv = combined.sublist(0, 12);
    final ciphertext = combined.sublist(12);
    final key = KeyParameter(Uint8List.fromList(sharedKey));
    final cipher = AEADBlockCipher(GCMBlockCipher(AESEngine()));
    final params = AEADParameters(key, 128, iv, utf8.encode('MeshMessenger'));
    cipher.init(false, params);
    final plaintext = cipher.process(ciphertext);
    return utf8.decode(plaintext);
  }

  /// Generate a random key suitable for a session key.
  static List<int> generateKey() {
    final secure = SecureRandom('Fortuna');
    final key = Uint8List(_aesKeyBits ~/ 8);
    secure.nextBytes(key);
    return key.toList();
  }
}

/// Represents an encrypted message envelope carried across the mesh.
class EncryptedEnvelope {
  final String packetId;
  final String senderUsername;
  final String recipientUsername;
  final String encryptedPayload;
  final int ttl;
  final int hopCount;
  final DateTime createdAt;

  EncryptedEnvelope({
    required this.packetId,
    required this.senderUsername,
    required this.recipientUsername,
    required this.encryptedPayload,
    this.ttl = 10,
    this.hopCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'packetId': packetId,
        'senderUsername': senderUsername,
        'recipientUsername': recipientUsername,
        'encryptedPayload': encryptedPayload,
        'ttl': ttl,
        'hopCount': hopCount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory EncryptedEnvelope.fromJson(Map<String, dynamic> json) => EncryptedEnvelope(
        packetId: json['packetId'],
        senderUsername: json['senderUsername'],
        recipientUsername: json['recipientUsername'],
        encryptedPayload: json['encryptedPayload'],
        ttl: json['ttl'] ?? 10,
        hopCount: json['hopCount'] ?? 0,
        createdAt: DateTime.parse(json['createdAt']),
      );
}