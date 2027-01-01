import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AwarenessScreen extends StatelessWidget {
  const AwarenessScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cyber Awareness Hub')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // INTRO CARD
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B1FA2), Color(0xFF512DA8)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.school, color: Colors.white, size: 40),
                    const SizedBox(height: 12),
                    const Text(
                      'Cyber Safety Education',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Learn how to protect yourself online and recognize cyber threats.',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // RECOGNIZING PHISHING
              _buildResourceCard(
                context,
                icon: Icons.phishing,
                title: 'Recognizing Phishing Attacks',
                description:
                    'Learn how to identify phishing emails and malicious links.',
                details: [
                  'Check sender email address carefully',
                  'Look for generic greetings (Dear Customer)',
                  'Never click links in suspicious emails',
                  'Verify by contacting the organization directly',
                  'Be wary of urgent requests for personal info',
                  'Check for spelling and grammar errors',
                ],
              ),

              const SizedBox(height: 16),

              // SAFE PASSWORD PRACTICES
              _buildResourceCard(
                context,
                icon: Icons.lock,
                title: 'Safe Password Practices',
                description:
                    'Best practices for creating and managing passwords.',
                details: [
                  'Use strong passwords (12+ characters)',
                  'Include uppercase, lowercase, numbers, symbols',
                  'Never use personal information in passwords',
                  'Use unique passwords for each account',
                  'Consider using a password manager',
                  'Enable two-factor authentication',
                  'Never share passwords with anyone',
                  'Change passwords regularly',
                ],
              ),

              const SizedBox(height: 16),

              // DIGITAL PRIVACY TIPS
              _buildResourceCard(
                context,
                icon: Icons.privacy_tip,
                title: 'Digital Privacy Tips',
                description: 'Protect your personal information online.',
                details: [
                  'Review privacy settings on social media',
                  'Limit what information you share publicly',
                  'Use VPN on public WiFi networks',
                  'Keep software and apps updated',
                  'Be cautious with app permissions',
                  'Avoid oversharing on social media',
                  'Use HTTPS websites for transactions',
                  'Monitor your accounts for suspicious activity',
                ],
              ),

              const SizedBox(height: 16),

              // REPORTING CYBERCRIME
              _buildResourceCard(
                context,
                icon: Icons.warning,
                title: 'Reporting Cybercrime',
                description: 'Know where and how to report cyber incidents.',
                details: [
                  'File a police complaint for serious incidents',
                  'Report to cybercrime authorities',
                  'Contact the platform/service provider',
                  'Keep evidence and documentation',
                  'Document date, time, and details',
                  'Save screenshots and messages',
                  'Do not engage with the attacker',
                ],
                actionButton: true,
                actionTitle: 'Visit Cybercrime Portal',
                actionUrl: 'https://cybercrime.gov.in',
              ),

              const SizedBox(height: 16),

              // SAFE ONLINE BEHAVIOR
              _buildResourceCard(
                context,
                icon: Icons.verified_user,
                title: 'Safe Online Behavior',
                description: 'General tips for staying safe online.',
                details: [
                  'Think before you click',
                  'Verify before trusting information',
                  'Use secure connections (HTTPS)',
                  'Install antivirus software',
                  'Back up your important data',
                  'Be skeptical of unsolicited offers',
                  'Educate yourself about new threats',
                  'Report suspicious activity',
                ],
              ),

              const SizedBox(height: 24),

              // HELPFUL RESOURCES
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Important Resources',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResourceButton(
                      icon: Icons.language,
                      title: 'Indian Cyber Crime Coordination Centre',
                      subtitle: 'cybercrime.gov.in',
                      onTap: () => _launchUrl('https://cybercrime.gov.in'),
                    ),
                    const SizedBox(height: 8),
                    _buildResourceButton(
                      icon: Icons.security,
                      title: 'FBI Internet Crime Complaint Center',
                      subtitle: 'ic3.gov (for international incidents)',
                      onTap: () => _launchUrl('https://www.ic3.gov'),
                    ),
                    const SizedBox(height: 8),
                    _buildResourceButton(
                      icon: Icons.call,
                      title: 'National Cyber Crime Helpline',
                      subtitle: '1930 (India)',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Call: 1930 (India)')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required List<String> details,
    bool actionButton = false,
    String actionTitle = '',
    String actionUrl = '',
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.blue, size: 24),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            description,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...details.map((detail) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '•',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.blue.shade300,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              detail,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade800,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  if (actionButton && actionTitle.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => _launchUrl(actionUrl),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        child: Text(actionTitle),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.green, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
