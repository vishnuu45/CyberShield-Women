import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

class SmartAnalyzerScreen extends StatefulWidget {
  const SmartAnalyzerScreen({super.key});
  @override
  State<SmartAnalyzerScreen> createState() => _SmartAnalyzerScreenState();
}

class _SmartAnalyzerScreenState extends State<SmartAnalyzerScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  File? _pickedFile;
  bool _isAnalyzing = false;
  String? _extractedText;
  List<Map<String, dynamic>> _urlResults = [];
  List<String> _scamPhrasesFound = [];
  int _scamScore = 0;
  String? _errorMessage;

  static final Map<String, List<String>> _scamKeywordGroups = {
    'Lottery / prize scam': [
      'won',
      'winner',
      'lottery',
      'lakhs',
      'crore',
      'claim now',
      'congratulations',
      'prize',
      'jackpot',
      'cash reward',
    ],
    'Urgency pressure': [
      'urgent',
      'immediately',
      'act now',
      'limited time',
      'expire',
      'last chance',
      'within 24 hours',
      'act fast',
    ],
    'Credential / financial phishing': [
      'verify your account',
      'otp',
      'bank details',
      'click here',
      'login immediately',
      'update your details',
      'card number',
      'suspended',
      'confirm your identity',
    ],
    'Fake job offer': [
      'job offer',
      'work from home',
      'selected for',
      'hiring now',
      'no experience needed',
      'earn daily',
      'part time job',
      'high salary',
    ],
  };

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _pickedFile = File(picked.path);
        _extractedText = null;
        _urlResults = [];
        _scamPhrasesFound = [];
        _scamScore = 0;
        _errorMessage = null;
      });
    }
  }

  List<String> _extractUrls(String text) {
    final regex = RegExp(r'((https?:\/\/|www\.)[^\s]+)', caseSensitive: false);
    final matches = regex.allMatches(text);
    final urls = <String>{};
    for (final m in matches) {
      var url = m.group(0) ?? '';
      url = _trimTrailingPunctuation(url);
      if (url.isNotEmpty) urls.add(url);
    }
    return urls.toList();
  }

  String _trimTrailingPunctuation(String url) {
    const trailingChars = ['.', ',', ')', ']', '}', '>', '"', "'"];
    var result = url;
    while (result.isNotEmpty &&
        trailingChars.contains(result[result.length - 1])) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  Map<String, dynamic> _analyzeScamLanguage(String text) {
    final lowerText = text.toLowerCase();
    final matchedGroups = <String>[];
    int score = 0;

    _scamKeywordGroups.forEach((groupName, keywords) {
      final hit = keywords.any((k) => lowerText.contains(k));
      if (hit) {
        matchedGroups.add(groupName);
        score += 25;
      }
    });

    return {'score': score > 100 ? 100 : score, 'groups': matchedGroups};
  }

  Future<void> _analyze() async {
    if (_pickedFile == null) return;

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
      _extractedText = null;
      _urlResults = [];
      _scamPhrasesFound = [];
      _scamScore = 0;
    });

    try {
      final token = await _authService.getIdToken();
      final ocrResult = await _apiService.extractTextFromImage(
        _pickedFile!,
        token ?? '',
      );
      final text = (ocrResult['extractedText'] ?? '').toString();

      setState(() {
        _extractedText = text.trim().isEmpty
            ? '(No readable text found in this image)'
            : text;
      });

      final scamAnalysis = _analyzeScamLanguage(text);
      setState(() {
        _scamScore = scamAnalysis['score'];
        _scamPhrasesFound = List<String>.from(scamAnalysis['groups']);
      });

      final urls = _extractUrls(text);
      final results = <Map<String, dynamic>>[];
      bool anyHigh = _scamScore >= 50;

      for (final url in urls.take(5)) {
        try {
          final check = await _apiService.checkPhishingUrl(url, idToken: token);
          results.add(check);
          if (check['verdict'] == 'HIGH') anyHigh = true;
        } catch (e) {
          results.add({
            'url': url,
            'verdict': 'ERROR',
            'riskScore': 0,
            'reasons': ['Could not check this URL: $e'],
          });
        }
      }

      setState(() {
        _urlResults = results;
      });

      if (anyHigh) {
        HapticFeedback.heavyImpact();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Analysis failed: $e';
      });
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Color _verdictColor(String verdict) {
    switch (verdict) {
      case 'HIGH':
        return Colors.red;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _scamScoreColor(int score) {
    if (score >= 50) return Colors.red;
    if (score >= 25) return Colors.orange;
    return Colors.green;
  }

  String _scamVerdictLabel(int score) {
    if (score >= 50) return 'LIKELY SCAM';
    if (score >= 25) return 'SUSPICIOUS';
    return 'NO SCAM LANGUAGE DETECTED';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screenshot Scam Analyzer')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.indigo.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analyze a Suspicious Screenshot',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Upload a screenshot of a message, email, or job offer. We extract '
                    'the text using OCR, check it for scam language patterns, and check '
                    'any links inside it for phishing risk — all in one step.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_pickedFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_pickedFile!, height: 200, fit: BoxFit.cover),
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
                    label: const Text('Pick Screenshot'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: (_pickedFile == null || _isAnalyzing)
                    ? null
                    : _analyze,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.travel_explore),
                label: Text(
                  _isAnalyzing ? 'Analyzing...' : 'Analyze Screenshot',
                ),
                style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
              ),
            ),
            const SizedBox(height: 20),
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
            if (_extractedText != null) ...[
              const Text(
                'Extracted Text',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SelectableText(_extractedText!),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _scamScoreColor(_scamScore).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _scamScoreColor(_scamScore).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber,
                          color: _scamScoreColor(_scamScore),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _scamVerdictLabel(_scamScore),
                          style: TextStyle(
                            color: _scamScoreColor(_scamScore),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Scam language score: $_scamScore/100'),
                    if (_scamPhrasesFound.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Patterns detected:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ..._scamPhrasesFound.map((g) => Text('• $g')),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (_urlResults.isNotEmpty) ...[
              const Text(
                'Links Found & Checked',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._urlResults.map((result) {
                final verdict = result['verdict']?.toString() ?? 'UNKNOWN';
                final color = _verdictColor(verdict);
                final reasons = (result['reasons'] as List<dynamic>? ?? [])
                    .map((r) => r.toString())
                    .toList();
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: color.withValues(alpha: 0.06),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result['url']?.toString() ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.circle, size: 10, color: color),
                            const SizedBox(width: 6),
                            Text(
                              'Risk: $verdict (${result['riskScore'] ?? 0}/100)',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...reasons.map((r) => Text('• $r')),
                      ],
                    ),
                  ),
                );
              }),
            ] else if (_extractedText != null && !_isAnalyzing)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No links were found in this screenshot.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
