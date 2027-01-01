import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

class ReportCallScreen extends StatefulWidget {
  const ReportCallScreen({super.key});
  @override
  State<ReportCallScreen> createState() => _ReportCallScreenState();
}

class _ReportCallScreenState extends State<ReportCallScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isAnalyzing = false;
  int _riskScore = 0;
  List<String> _matchedIndicators = [];
  bool _analyzed = false;
  bool _submitted = false;
  String? _errorMessage;

  // Rule-based scam-call keyword groups. Transparent and inspectable —
  // not AI, not real-time call interception (Android restricts that for
  // third-party apps). The user manually describes the call.
  static final Map<String, List<String>> _scamCallGroups = {
    'OTP / PIN request': ['otp', 'pin', 'cvv', 'one time password'],
    'Fake authority impersonation': [
      'police',
      'cyber cell',
      'income tax',
      'court',
      'rbi',
      'government officer',
      'bank manager',
      'customs',
    ],
    'Urgent payment demand': [
      'pay immediately',
      'transfer money',
      'urgent payment',
      'fine',
      'penalty',
      'pay now',
      'send money',
    ],
    'Fake KYC': ['kyc', 'update your kyc', 'kyc expired', 'kyc verification'],
    'Account blocking threat': [
      'account will be blocked',
      'account suspended',
      'block your account',
      'deactivate',
      'account frozen',
    ],
    'Remote access app request': [
      'anydesk',
      'teamviewer',
      'remote access',
      'install app',
      'screen share',
      'quick support',
    ],
    'Lottery / prize scam': [
      'won',
      'lottery',
      'prize',
      'lucky draw',
      'lakhs',
      'crore',
    ],
  };

  void _analyzeCall() {
    final description = _descriptionController.text.toLowerCase();

    final matched = <String>[];
    int score = 0;

    _scamCallGroups.forEach((groupName, keywords) {
      final hit = keywords.any((k) => description.contains(k));
      if (hit) {
        matched.add(groupName);
        score += 18;
      }
    });

    score = score > 100 ? 100 : score;

    setState(() {
      _riskScore = score;
      _matchedIndicators = matched;
      _analyzed = true;
    });

    if (score >= 54) {
      HapticFeedback.heavyImpact();
    }
  }

  String _riskLabel(int score) {
    if (score >= 54) return 'HIGH RISK — LIKELY SCAM CALL';
    if (score >= 18) return 'MEDIUM RISK — SUSPICIOUS';
    return 'LOW RISK';
  }

  Color _riskColor(int score) {
    if (score >= 54) return Colors.red;
    if (score >= 18) return Colors.orange;
    return Colors.green;
  }

  Future<void> _submitReport() async {
    if (_phoneController.text.trim().isEmpty) {
      setState(
        () => _errorMessage = 'Please enter the caller\'s phone number.',
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final token = await _authService.getIdToken();
      final description =
          'Scam Call Analysis — Risk: ${_riskLabel(_riskScore)} ($_riskScore/100). '
          'Caller: ${_phoneController.text.trim()}. '
          'Indicators: ${_matchedIndicators.isEmpty ? "none" : _matchedIndicators.join(", ")}. '
          'Notes: ${_descriptionController.text.trim()}';

      await _apiService.submitIncident(
        'SUSPICIOUS_CALL',
        description,
        0.0,
        0.0,
        token ?? '',
      );

      setState(() {
        _submitted = true;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to submit report: $e';
      });
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scam Call Analyzer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.deepOrange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analyze a Suspicious Call',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Android does not allow apps to record or transcribe live calls. '
                    'Describe what the caller said, and we\'ll scan it for known scam '
                    'patterns — OTP requests, fake authority claims, urgent payment '
                    'demands, and more.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Caller Phone Number',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: 'e.g. +91 98765 43210',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'What did the caller say?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Describe the call in your own words...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _analyzeCall,
                icon: const Icon(Icons.travel_explore),
                label: const Text('Analyze Call'),
              ),
            ),
            if (_analyzed) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _riskColor(_riskScore).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _riskColor(_riskScore).withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _riskLabel(_riskScore),
                      style: TextStyle(
                        color: _riskColor(_riskScore),
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Score: $_riskScore/100'),
                    if (_matchedIndicators.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Indicators detected:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ..._matchedIndicators.map((g) => Text('• $g')),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _isAnalyzing ? null : _submitReport,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.report),
                label: Text(_isAnalyzing ? 'Submitting...' : 'Submit Report'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_submitted)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 10),
                    Expanded(child: Text('Report submitted successfully.')),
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
          ],
        ),
      ),
    );
  }
}
