import 'package:flutter/material.dart';

class PasswordStrengthScreen extends StatefulWidget {
  const PasswordStrengthScreen({super.key});

  @override
  State<PasswordStrengthScreen> createState() => _PasswordStrengthScreenState();
}

class _PasswordStrengthScreenState extends State<PasswordStrengthScreen> {
  final _controller = TextEditingController();
  bool _obscure = true;

  static const List<String> _commonWeak = [
    'password',
    '123456',
    '123456789',
    'qwerty',
    'abc123',
    'password1',
    '111111',
    '12345678',
    'letmein',
    'iloveyou',
    'admin',
    'welcome',
    'monkey',
    '1234567890',
  ];

  Map<String, dynamic> _score(String pw) {
    if (pw.isEmpty) {
      return {
        'score': 0,
        'label': '',
        'color': Colors.grey,
        'tips': <String>[],
      };
    }

    int score = 0;
    final tips = <String>[];

    // Length
    if (pw.length >= 8) {
      score += 20;
    } else {
      tips.add('Use at least 8 characters');
    }
    if (pw.length >= 12) score += 10;
    if (pw.length >= 16) score += 10;

    // Character variety
    final hasLower = pw.contains(RegExp(r'[a-z]'));
    final hasUpper = pw.contains(RegExp(r'[A-Z]'));
    final hasDigit = pw.contains(RegExp(r'[0-9]'));
    final hasSpecial = pw.contains(
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-\[\]/\\]'),
    );

    if (hasLower) {
      score += 10;
    } else {
      tips.add('Add lowercase letters');
    }
    if (hasUpper) {
      score += 15;
    } else {
      tips.add('Add uppercase letters');
    }
    if (hasDigit) {
      score += 15;
    } else {
      tips.add('Add numbers');
    }
    if (hasSpecial) {
      score += 20;
    } else {
      tips.add('Add special characters (!@#\$ etc.)');
    }

    // Penalize common weak passwords
    final lower = pw.toLowerCase();
    if (_commonWeak.any((w) => lower == w || lower.contains(w))) {
      score -= 40;
      tips.add('Avoid common passwords/dictionary words');
    }

    // Penalize repeated characters (aaa, 1111)
    if (RegExp(r'(.)\1{2,}').hasMatch(pw)) {
      score -= 10;
      tips.add('Avoid repeating the same character');
    }

    // Penalize sequential patterns (abcd, 1234)
    if (_hasSequential(lower)) {
      score -= 10;
      tips.add('Avoid sequential patterns like "1234" or "abcd"');
    }

    if (score < 0) score = 0;
    if (score > 100) score = 100;

    String label;
    Color color;
    if (score >= 80) {
      label = 'Very Strong';
      color = Colors.green;
    } else if (score >= 60) {
      label = 'Strong';
      color = Colors.lightGreen;
    } else if (score >= 40) {
      label = 'Moderate';
      color = Colors.orange;
    } else if (score >= 20) {
      label = 'Weak';
      color = Colors.deepOrange;
    } else {
      label = 'Very Weak';
      color = Colors.red;
    }

    return {'score': score, 'label': label, 'color': color, 'tips': tips};
  }

  bool _hasSequential(String s) {
    const sequences = ['abcdefghijklmnopqrstuvwxyz', '01234567890'];
    for (final seq in sequences) {
      for (int i = 0; i <= seq.length - 4; i++) {
        if (s.contains(seq.substring(i, i + 4))) return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final result = _score(_controller.text);
    final score = result['score'] as int;

    return Scaffold(
      appBar: AppBar(title: const Text('Password Strength Checker')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              obscureText: _obscure,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Enter a password to check',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_controller.text.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: score / 100,
                  minHeight: 12,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation(result['color'] as Color),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${result['label']} ($score/100)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: result['color'] as Color,
                ),
              ),
              const SizedBox(height: 16),
              if ((result['tips'] as List).isNotEmpty) ...[
                const Text(
                  'Suggestions:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                ...(result['tips'] as List<String>).map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_right, size: 20),
                        Expanded(child: Text(t)),
                      ],
                    ),
                  ),
                ),
              ] else
                const Text('This password meets all strength criteria.'),
            ],
          ],
        ),
      ),
    );
  }
}
