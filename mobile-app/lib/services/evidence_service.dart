import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'auth_service.dart';
import 'api_service.dart';
import 'encryption_service.dart';

class EvidenceService {
  static final EvidenceService _instance = EvidenceService._internal();

  factory EvidenceService() {
    return _instance;
  }

  EvidenceService._internal();

  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  final EncryptionService _encryptionService = EncryptionService();

  /// Upload encrypted evidence.
  ///
  /// The file bytes are encrypted first.
  /// The encrypted bytes are then written to a temporary file
  /// and uploaded to the Spring Boot backend as multipart/form-data.
  ///
  /// Returns the evidence ID as a String.
  Future<String> uploadEvidence(List<int> fileBytes, String fileType) async {
    File? temporaryFile;

    try {
      // Get Firebase ID token.
      final idToken = await _authService.getIdToken();

      if (idToken == null || idToken.isEmpty) {
        throw Exception('User not authenticated');
      }

      // Encrypt the original file bytes.
      final encrypted = await _encryptionService.encryptBytes(fileBytes);

      final ciphertext = encrypted['ciphertext'];
      final iv = encrypted['iv'];

      if (ciphertext == null || iv == null) {
        throw Exception('Encryption failed');
      }

      /*
       * The current Spring Boot EvidenceController expects:
       *
       * multipart/form-data
       *   file
       *   iv
       *   fileType
       *
       * Therefore, create a temporary file containing
       * the encrypted bytes.
       *
       * Note:
       * ciphertext is currently returned as a String by
       * EncryptionService. We convert it to bytes here.
       */

      final tempDirectory = Directory.systemTemp;

      temporaryFile = File(
        '${tempDirectory.path}${Platform.pathSeparator}'
        'cybershield_evidence_${DateTime.now().millisecondsSinceEpoch}.enc',
      );

      await temporaryFile.writeAsString(ciphertext);

      // Upload encrypted evidence.
      final response = await _apiService.uploadEvidence(
        temporaryFile,
        iv,
        fileType,
        idToken,
      );

      final rawId = response['id'];

      if (rawId == null) {
        throw Exception('No evidence ID returned');
      }

      final evidenceId = rawId.toString();

      debugPrint('Evidence uploaded successfully with ID: $evidenceId');

      return evidenceId;
    } catch (e) {
      debugPrint('Evidence upload error: $e');
      rethrow;
    } finally {
      // Remove temporary file after upload.
      if (temporaryFile != null) {
        try {
          if (await temporaryFile.exists()) {
            await temporaryFile.delete();
          }
        } catch (e) {
          debugPrint('Could not delete temporary evidence file: $e');
        }
      }
    }
  }

  /// Download and decrypt evidence owned by the signed-in user.
  Future<List<int>> downloadEvidence(String evidenceId) async {
    try {
      final idToken = await _authService.getIdToken();

      if (idToken == null || idToken.isEmpty) {
        throw Exception('User not authenticated');
      }

      final payload = await _apiService.downloadEvidence(evidenceId, idToken);
      final iv = payload['iv']?.toString();
      final encryptedDataBase64 = payload['encryptedDataBase64']?.toString();

      if (iv == null ||
          iv.isEmpty ||
          encryptedDataBase64 == null ||
          encryptedDataBase64.isEmpty) {
        throw Exception('Incomplete encrypted evidence payload from server');
      }

      // Upload writes the Base64 ciphertext string to a file; decode the
      // server Base64 wrapper back to the ciphertext string before decrypting.
      final ciphertext = utf8.decode(base64Decode(encryptedDataBase64));
      return await _encryptionService.decryptBytes(ciphertext, iv);
    } catch (e) {
      debugPrint('Evidence download error: $e');
      rethrow;
    }
  }
}
