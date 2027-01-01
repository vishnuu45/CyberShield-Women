import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AES-256-CBC Evidence Encryption Verification', () {
    test('encrypts and decrypts evidence bytes symmetrically', () {
      final key = encrypt.Key.fromSecureRandom(32);
      final iv = encrypt.IV.fromSecureRandom(16);
      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc),
      );

      final originalBytes = utf8.encode('CyberShield digital evidence payload');
      final encrypted = encrypter.encryptBytes(originalBytes, iv: iv);
      final ciphertextBase64 = base64Encode(encrypted.bytes);

      // Simulate backend upload/download Base64 wrapper roundtrip
      final serverStoredBytes = utf8.encode(ciphertextBase64);
      final serverDownloadBase64 = base64Encode(serverStoredBytes);
      final recoveredCiphertext = utf8.decode(base64Decode(serverDownloadBase64));

      final decryptedBytes = encrypter.decryptBytes(
        encrypt.Encrypted(base64Decode(recoveredCiphertext)),
        iv: iv,
      );

      expect(utf8.decode(decryptedBytes), 'CyberShield digital evidence payload');
    });
  });
}
