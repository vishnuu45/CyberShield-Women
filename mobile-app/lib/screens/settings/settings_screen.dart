import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app_localization.dart';
import '../../main.dart';

import '../../main.dart' show setAppLanguage, setAppTheme;
import '../../services/user_profile_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();

  String _language = 'English';
  String _theme = 'light';
  bool _loading = true;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final profile = await UserProfileService.instance.getProfile(user.uid);
        if (profile != null) {
          _name.text = profile['fullName']?.toString() ?? '';
          _phone.text = profile['phoneNumber']?.toString() ?? '';
          _emergencyName.text =
              profile['emergencyContactName']?.toString() ?? '';
          _emergencyPhone.text =
              profile['emergencyContactPhone']?.toString() ?? '';
        }
      }
      if (!mounted) return;
      setState(() {
        _language = prefs.getString('language') ?? 'English';
        _theme = prefs.getString('themeMode') ?? 'light';
        if (!['light', 'dark', 'system'].contains(_theme)) _theme = 'light';
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _message = 'Could not load settings: $e';
        });
      }
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _message = tr('Please sign in again.'));
      return;
    }

    setState(() {
      _saving = true;
      _message = null;
    });

    try {
      await UserProfileService.instance.saveProfile(
        user: user,
        fullName: _name.text.trim(),
        phoneNumber: _phone.text.trim(),
        emergencyContactName: _emergencyName.text.trim(),
        emergencyContactPhone: _emergencyPhone.text.trim(),
      );

      await setAppLanguage(_language);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeMode', _theme.toLowerCase());

      await setAppTheme(
        _theme.toLowerCase() == 'system'
            ? ThemeMode.system
            : _theme.toLowerCase() == 'dark'
            ? ThemeMode.dark
            : ThemeMode.light,
      );
      await setAppTheme(
        _theme.toLowerCase() == 'system'
            ? ThemeMode.system
            : _theme.toLowerCase() == 'dark'
            ? ThemeMode.dark
            : ThemeMode.light,
      );

      if (!mounted) return;
      setState(() => _message = tr('Settings saved successfully.'));
    } catch (e) {
      if (mounted) setState(() => _message = 'Could not save settings: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: tr(label),
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Settings'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          tr('Personal information'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _name,
                          decoration: _decoration(
                            'Full name',
                            Icons.person_outline,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? tr('Enter your full name')
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          decoration: _decoration(
                            'Phone number',
                            Icons.phone_outlined,
                          ),
                          validator: (value) {
                            if (!RegExp(
                              r'^\+?[0-9]{10,15}$',
                            ).hasMatch(value?.trim() ?? '')) {
                              return tr('Enter a valid phone number');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emergencyName,
                          decoration: _decoration(
                            'Emergency contact name',
                            Icons.contact_phone_outlined,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emergencyPhone,
                          keyboardType: TextInputType.phone,
                          decoration: _decoration(
                            'Emergency contact phone',
                            Icons.emergency_outlined,
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(
                          tr('App preferences'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _language,
                          decoration: _decoration('Language', Icons.language),
                          items: const [
                            DropdownMenuItem(
                              value: 'English',
                              child: Text('English'),
                            ),
                            DropdownMenuItem(
                              value: 'Telugu',
                              child: Text('తెలుగు (Telugu)'),
                            ),
                            DropdownMenuItem(
                              value: 'Tamil',
                              child: Text('தமிழ் (Tamil)'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null)
                              setState(() => _language = value);
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: _theme,
                          decoration: _decoration(
                            'Appearance',
                            Icons.palette_outlined,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'light',
                              child: Text(tr('Light')),
                            ),
                            DropdownMenuItem(
                              value: 'dark',
                              child: Text(tr('Dark')),
                            ),
                            DropdownMenuItem(
                              value: 'system',
                              child: Text(tr('System default')),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _theme = value);
                          },
                        ),
                        if (_message != null) ...[
                          const SizedBox(height: 16),
                          Text(_message!),
                        ],
                        const SizedBox(height: 22),
                        SizedBox(
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _saveSettings,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              _saving ? tr('Saving...') : tr('Save Settings'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
