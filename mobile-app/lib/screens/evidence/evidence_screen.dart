import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/evidence_service.dart';
import '../../services/auth_service.dart';

class EvidenceScreen extends StatefulWidget {
  const EvidenceScreen({super.key});
  @override
  State<EvidenceScreen> createState() => _EvidenceScreenState();
}

class _EvidenceScreenState extends State<EvidenceScreen> {
  final ApiService _apiService = ApiService();
  final EvidenceService _evidenceService = EvidenceService();
  final AuthService _authService = AuthService();

  File? _pickedFile;
  bool _isUploading = false;
  String? _lastUploadedId;
  String? _errorMessage;

  List<dynamic> _myEvidence = [];
  bool _loadingList = true;

  @override
  void initState() {
    super.initState();
    _fetchMyEvidence();
  }

  Future<void> _fetchMyEvidence() async {
    setState(() => _loadingList = true);
    try {
      final token = await _authService.getIdToken();
      if (token == null || token.isEmpty) {
        if (mounted) setState(() => _loadingList = false);
        return;
      }
      final items = await _apiService.getMyEvidence(token);
      if (mounted) {
        setState(() {
          _myEvidence = items;
          _loadingList = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingList = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _pickedFile = File(picked.path);
        _lastUploadedId = null;
        _errorMessage = null;
      });
    }
  }

  Future<void> _uploadEvidence() async {
    if (_pickedFile == null) return;

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      final token = await _authService.getIdToken();
      if (token == null || token.isEmpty) {
        throw Exception('You must be logged in to upload evidence.');
      }

      final bytes = await _pickedFile!.readAsBytes();
      final id = await _evidenceService.uploadEvidence(bytes, 'IMAGE');

      setState(() {
        _lastUploadedId = id;
        _pickedFile = null;
      });

      await _fetchMyEvidence();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evidence Vault')),
      body: RefreshIndicator(
        onRefresh: _fetchMyEvidence,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Secure Evidence Storage',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Photos are encrypted with AES-256 on your device before '
                    'being uploaded. The server only ever stores encrypted data.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_pickedFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_pickedFile!, height: 220, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Pick Image'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: (_pickedFile == null || _isUploading)
                    ? null
                    : _uploadEvidence,
                icon: _isUploading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.lock),
                label: Text(
                  _isUploading
                      ? 'Encrypting & Uploading...'
                      : 'Encrypt & Upload',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_lastUploadedId != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Evidence uploaded and encrypted. ID: $_lastUploadedId',
                      ),
                    ),
                  ],
                ),
              ),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 28),
            const Text(
              'Your Encrypted Evidence',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_loadingList)
              const Center(child: CircularProgressIndicator())
            else if (_myEvidence.isEmpty)
              const Text(
                'No evidence uploaded yet.',
                style: TextStyle(color: Colors.grey),
              )
            else
              ..._myEvidence.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.lock, color: Colors.deepPurple),
                    title: Text(item['fileType'] ?? 'IMAGE'),
                    subtitle: Text('Uploaded: ${item['uploadedAt'] ?? ''}'),
                    trailing: Text('#${item['id']}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
