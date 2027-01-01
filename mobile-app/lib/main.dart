import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'screens/sos/sos_screen.dart';
import 'screens/sos/sos_history_screen.dart';
import 'screens/phishing/phishing_check_screen.dart';
import 'screens/incidents/report_incident_screen.dart';
import 'screens/incidents/my_incidents_screen.dart';
import 'screens/home/safe_route_simple_screen.dart';
import 'screens/evidence/evidence_screen.dart';
import 'screens/awareness/awareness_screen.dart';
import 'screens/analyzer/smart_analyzer_screen.dart';
import 'screens/calls/report_call_screen.dart';
import 'screens/police_stations/police_stations_screen.dart';
import 'screens/settings/emergency_contact_screen.dart';
import 'screens/about/about_screen.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/settings/profile_setup_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'services/user_profile_service.dart';
import 'app_localization.dart';

// Global theme controller — toggled from the Dashboard app bar.
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<String> languageNotifier = ValueNotifier<String>('English');

Future<void> setAppTheme(ThemeMode mode) async {
  themeNotifier.value = mode;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('themeMode', mode.name);
}

Future<void> setAppLanguage(String language) async {
  setCurrentAppLanguage(language);
  languageNotifier.value = language;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('language', language);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();

  final savedTheme = prefs.getString('themeMode') ?? 'light';
  final savedLanguage = prefs.getString('language') ?? 'English';

  themeNotifier.value = ThemeMode.values.firstWhere(
    (mode) => mode.name == savedTheme,
    orElse: () => ThemeMode.light,
  );

  languageNotifier.value = savedLanguage;
  setCurrentAppLanguage(savedLanguage);

  runApp(const CyberShieldApp());
}

class CyberShieldApp extends StatelessWidget {
  const CyberShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, language, _) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: themeNotifier,
          builder: (context, mode, _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'CyberShield Women',
              themeMode: mode,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.deepPurple,
                  brightness: Brightness.light,
                ),
                scaffoldBackgroundColor: const Color(0xFFF9F5FF),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.deepPurple,
                  brightness: Brightness.dark,
                ),
              ),
              home: const AuthPage(),
            );
          },
        );
      },
    );
  }
}

// ============================================================
// AUTH PAGE
// ============================================================

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _continueAfterAuth(User user) async {
    final needsProfile = await UserProfileService.instance.needsProfile(user);

    if (!mounted) return;

    if (needsProfile) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    }
  }

  Future<void> _authenticate() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter your email and password.', isError: true);
      return;
    }
    if (password.length < 6) {
      _showMessage(
        'Password must contain at least 6 characters.',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      UserCredential credential;
      if (_isLogin) {
        credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      if (!mounted) return;
      _showMessage(
        _isLogin ? 'Login successful!' : 'Account created successfully!',
      );
      await _continueAfterAuth(credential.user!);
      debugPrint('Firebase user: ${credential.user?.uid}');
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'email-already-in-use':
          message = 'An account already exists with this email.';
          break;
        case 'weak-password':
          message = 'Please choose a stronger password.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        default:
          message = e.message ?? 'Authentication failed.';
      }
      if (mounted) _showMessage(message, isError: true);
    } catch (e) {
      if (mounted) {
        _showMessage('Something went wrong. Please try again.', isError: true);
      }
      debugPrint('Authentication error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      final user = userCredential.user;

      if (user == null || !mounted) {
        return;
      }

      await _continueAfterAuth(user);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showMessage(e.message ?? 'Google sign-in failed.', isError: true);
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');

      if (mounted) {
        _showMessage(
          'Could not sign in with Google. Check your Firebase configuration.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMessage(
        'Enter your email address above first, then tap Forgot password.',
        isError: true,
      );
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (mounted) {
        _showMessage('Password reset email sent to $email. Check your inbox.');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showMessage(e.message ?? 'Could not send reset email.', isError: true);
      }
    } catch (e) {
      if (mounted) {
        _showMessage(
          'Could not send reset email. Please try again.',
          isError: true,
        );
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                children: [
                  _buildLogo(),
                  const SizedBox(height: 22),
                  const Text(
                    'CyberShield Women',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr('Your safety. Your protection. Your confidence.'),
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 35),
                  _buildAuthCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE91E63), Color(0xFF673AB7), Color(0xFF3949AB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF673AB7).withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.shield_rounded, size: 68, color: Colors.white),
          Positioned(
            bottom: 21,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Color(0xFFE91E63),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.deepPurple.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildModeButton(
                    title: tr('Login'),
                    selected: _isLogin,
                    onTap: () => setState(() => _isLogin = true),
                  ),
                ),
                Expanded(
                  child: _buildModeButton(
                    title: tr('Register'),
                    selected: !_isLogin,
                    onTap: () => setState(() => _isLogin = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              _isLogin ? tr('Welcome back') : tr('Create your account'),
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              _isLogin
                  ? tr('Login to access your safety dashboard.')
                  : tr('Create an account to use CyberShield Women.'),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: tr('Email address'),
                hintText: 'example@gmail.com',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _authenticate(),
              decoration: InputDecoration(
                labelText: tr('Password'),
                hintText: tr('Enter your password'),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (_isLogin)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _resetPassword,
                  child: Text(tr('Forgot password?')),
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _isLoading ? null : _authenticate,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isLogin ? tr('LOGIN') : tr('CREATE ACCOUNT'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _signInWithGoogle,
              icon: const Icon(Icons.g_mobiledata, size: 30),
              label: Text(tr('Continue with Google')),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                side: BorderSide(
                  color: Colors.deepPurple.withValues(alpha: 0.35),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              tr('Your account is protected using Firebase Authentication.'),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? Colors.deepPurple.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.deepPurple : Colors.grey.shade600,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SAFETY STATS STRIP
// ============================================================

class SafetyStatsStrip extends StatefulWidget {
  const SafetyStatsStrip({super.key});
  @override
  State<SafetyStatsStrip> createState() => _SafetyStatsStripState();
}

class _SafetyStatsStripState extends State<SafetyStatsStrip> {
  int? _incidentCount;
  int? _evidenceCount;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final token = await AuthService().getIdToken();
      if (token == null || token.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final api = ApiService();
      final results = await Future.wait([
        api.getMyIncidents(token),
        api.getMyEvidence(token),
      ]);
      if (mounted) {
        setState(() {
          _incidentCount = results[0].length;
          _evidenceCount = results[1].length;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            icon: Icons.report,
            label: tr('Incidents Reported'),
            value: _loading ? '...' : '${_incidentCount ?? 0}',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            icon: Icons.lock,
            label: tr('Evidence Secured'),
            value: _loading ? '...' : '${_evidenceCount ?? 0}',
            color: Colors.deepPurple,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DASHBOARD
// ============================================================

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CyberShield Women',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: isDark
                ? tr('Switch to light mode')
                : tr('Switch to dark mode'),
            onPressed: () {
              setAppTheme(isDark ? ThemeMode.light : ThemeMode.dark);
            },
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: tr('Logout'),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthPage()),
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B1FA2), Color(0xFF512DA8)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tr('Welcome to CyberShield Women'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.email ?? 'User',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SafetyStatsStrip(),
              const SizedBox(height: 24),
              Text(
                tr('Safety Services'),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),

              _sectionHeader(context, tr('Emergency')),
              const SizedBox(height: 10),
              _buildServiceCard(
                context,
                icon: Icons.emergency,
                title: tr('SOS Emergency'),
                description: tr(
                  'Hold to send an emergency alert with your live location.',
                ),
                color: Colors.red,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SosScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.history,
                title: tr('SOS History'),
                description: tr('View your past SOS alerts and their status.'),
                color: Colors.redAccent,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SosHistoryScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.contact_phone,
                title: tr('Emergency Contacts'),
                description: tr(
                  'Manage who receives your location during SOS.',
                ),
                color: Colors.pink,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmergencyContactScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.directions,
                title: tr('Safe Routes'),
                description: tr('Get a real route to a safe destination.'),
                color: Colors.green,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SafeRouteSimpleScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.local_police,
                title: tr('Nearby Police Stations'),
                description: tr('Find and contact the closest police station.'),
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PoliceStationsScreen(),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              _sectionHeader(context, tr('Incident Reporting')),
              const SizedBox(height: 10),
              _buildServiceCard(
                context,
                icon: Icons.report,
                title: tr('Report Incident'),
                description: tr('Report a cyber or safety-related incident.'),
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportIncidentScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.list_alt,
                title: tr('My Incidents'),
                description: tr('View your submitted safety incidents.'),
                color: Colors.teal,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyIncidentsScreen()),
                ),
              ),

              const SizedBox(height: 24),
              _sectionHeader(context, tr('Cyber Safety Tools')),
              const SizedBox(height: 10),
              _buildServiceCard(
                context,
                icon: Icons.travel_explore,
                title: tr('Screenshot Scam Analyzer'),
                description: tr(
                  'Extract text (OCR) from a screenshot and detect scam patterns.',
                ),
                color: Colors.indigo,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SmartAnalyzerScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.security,
                title: tr('Phishing URL Checker'),
                description: tr(
                  'Check if a URL shows phishing risk indicators.',
                ),
                color: Colors.blueGrey,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PhishingCheckScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.phone_disabled,
                title: tr('Scam Call Analyzer'),
                description: tr(
                  'Analyze a suspicious call for scam indicators.',
                ),
                color: Colors.deepOrange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportCallScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.lock,
                title: tr('Evidence Vault'),
                description: tr('Securely store AES-256 encrypted evidence.'),
                color: Colors.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EvidenceScreen()),
                ),
              ),

              const SizedBox(height: 24),
              _sectionHeader(context, tr('Learn & Help')),
              const SizedBox(height: 10),
              _buildServiceCard(
                context,
                icon: Icons.school,
                title: tr('Awareness Hub'),
                description: tr('Learn about cyber safety and best practices.'),
                color: Colors.brown,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AwarenessScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.info_outline,
                title: tr('About & Help'),
                description: tr(
                  'App version, author info, and support contacts.',
                ),
                color: Colors.cyan,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _buildServiceCard(
                context,
                icon: Icons.settings,
                title: tr('Settings & Profile'),
                description: tr(
                  'Update your profile, emergency contact, language, and theme.',
                ),
                color: Colors.deepPurple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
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
