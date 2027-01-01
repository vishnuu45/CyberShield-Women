import 'dart:convert';
import 'dart:math';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();

  factory EncryptionService() {
    return _instance;
  }

  EncryptionService._internal();

  static const String _keyStorageKey = 'aes_encryption_key';
  static const int _keySize = 32; // 256-bit key

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  /// Initialize or retrieve the encryption key
  Future<String> _getOrCreateKey() async {
    String? storedKey = await _secureStorage.read(key: _keyStorageKey);

    if (storedKey != null) {
      return storedKey;
    }

    // Generate new key
    final random = Random.secure();
    final values = List<int>.generate(_keySize, (i) => random.nextInt(256));
    final key = base64Encode(values);

    // Store securely
    await _secureStorage.write(key: _keyStorageKey, value: key);

    return key;
  }

  /// Encrypt bytes using AES-256-CBC
  Future<Map<String, String>> encryptBytes(List<int> data) async {
    try {
      final keyStr = await _getOrCreateKey();
      final keyBytes = base64Decode(keyStr);
      final key = encrypt.Key(keyBytes);

      // Generate random IV
      final iv = encrypt.IV.fromSecureRandom(16);

      // Create cipher
      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc),
      );

      // Encrypt
      final encrypted = encrypter.encryptBytes(data, iv: iv);

      return {
        'ciphertext': base64Encode(encrypted.bytes),
        'iv': base64Encode(iv.bytes),
      };
    } catch (e) {
      rethrow;
    }
  }

  /// Decrypt bytes using AES-256-CBC
  Future<List<int>> decryptBytes(String ciphertext, String ivStr) async {
    try {
      final keyStr = await _getOrCreateKey();
      final keyBytes = base64Decode(keyStr);
      final key = encrypt.Key(keyBytes);

      final ciphertextBytes = base64Decode(ciphertext);
      final iv = encrypt.IV(base64Decode(ivStr));

      // Create cipher
      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc),
      );

      // Decrypt
      final decrypted = encrypter.decryptBytes(
        encrypt.Encrypted(ciphertextBytes),
        iv: iv,
      );

      return decrypted;
    } catch (e) {
      rethrow;
    }
  }

  /// Encrypt string
  Future<Map<String, String>> encryptString(String data) async {
    final bytes = utf8.encode(data);
    return encryptBytes(bytes);
  }

  /// Decrypt string
  Future<String> decryptString(String ciphertext, String iv) async {
    final decryptedBytes = await decryptBytes(ciphertext, iv);
    return utf8.decode(decryptedBytes);
  }
}
