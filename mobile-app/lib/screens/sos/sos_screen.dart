import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/location_service.dart';
import '../../services/firestore_sos_service.dart';
import 'sos_history_screen.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin {
  final LocationService locationService = LocationService();
  final FirestoreSosService sosService = FirestoreSosService();
  static const FlutterSecureStorage storage = FlutterSecureStorage();

  bool sosActive = false;
  bool isLoading = false;
  bool holdTriggered = false;

  StreamSubscription? locationSub;
  late final AnimationController holdController;

  @override
  void initState() {
    super.initState();

    holdController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    holdController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !holdTriggered) {
        holdTriggered = true;
        HapticFeedback.heavyImpact();
        _handleSos();
      }
    });
  }

  @override
  void dispose() {
    holdController.dispose();
    locationSub?.cancel();
    super.dispose();
  }

  Future<void> _showMessage(String message) async {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openSmsApp(double lat, double lng) async {
    final phone = await storage.read(key: 'emergency_contact_phone');

    if (phone == null || phone.trim().isEmpty) {
      await _showMessage(
        'SOS is active, but no emergency contact is saved. '
        'Add an emergency contact from the Dashboard.',
      );
      return;
    }

    final locationLink = 'https://maps.google.com/?q=$lat,$lng';

    final message = 'EMERGENCY: I need help. My location: $locationLink';

    final uri = Uri(
      scheme: 'sms',
      path: phone.trim(),
      queryParameters: {'body': message},
    );

    try {
      // Requests Android to open the default SMS application.
      // Android may still show a chooser if no default is configured.
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!opened) {
        await _showMessage(
          'Could not open the SMS application. '
          'Please set Messages as your default SMS app.',
        );
      }
    } catch (e) {
      debugPrint('SMS launch error: $e');
      await _showMessage('SOS is active, but the SMS app could not be opened.');
    }
  }

  Future<void> _activateSos() async {
    final granted = await locationService.requestPermission();

    if (!granted) {
      await _showMessage('Location permission is required to activate SOS.');
      return;
    }

    final position = await locationService.getCurrentLocation();

    await sosService.startSos(position.latitude, position.longitude);

    if (!mounted) return;

    setState(() {
      sosActive = true;
    });

    // Start location updates before opening the SMS application.
    locationSub = locationService.streamLocation().listen(
      (position) async {
        try {
          await sosService.updateLocation(
            position.latitude,
            position.longitude,
          );
        } catch (e) {
          debugPrint('SOS location update error: $e');
        }
      },
      onError: (Object error) {
        debugPrint('Location stream error: $error');
      },
    );

    await _openSmsApp(position.latitude, position.longitude);

    await _showMessage(
      'SOS activated. Live location updates have started. '
      'Review the emergency message and press Send.',
    );
  }

  Future<void> _deactivateSos() async {
    await locationSub?.cancel();
    locationSub = null;

    await sosService.stopSos();

    if (!mounted) return;

    setState(() {
      sosActive = false;
    });

    await _showMessage('SOS deactivated. Location updates have stopped.');
  }

  Future<void> _handleSos() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      if (sosActive) {
        await _deactivateSos();
      } else {
        await _activateSos();
      }
    } catch (e, stackTrace) {
      debugPrint('SOS operation failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      await _showMessage(
        'SOS operation failed. Check location permission '
        'and your internet connection. Details: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }

      holdController.reset();
      holdTriggered = false;
    }
  }

  void _onHoldStart() {
    if (isLoading) return;

    HapticFeedback.selectionClick();
    holdController.forward();
  }

  void _onHoldEnd() {
    if (!holdTriggered) {
      holdController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS Emergency'),
        actions: [
          IconButton(
            tooltip: 'SOS History',
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SosHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Press and hold the SOS button for about 2 seconds. '
                'Your location will be shared with the SOS service, '
                'and your default SMS app will open with an emergency '
                'message ready for you to send.',
              ),
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTapDown: (_) => _onHoldStart(),
                  onTapUp: (_) => _onHoldEnd(),
                  onTapCancel: _onHoldEnd,
                  child: AnimatedBuilder(
                    animation: holdController,
                    builder: (context, child) {
                      return SizedBox(
                        width: 220,
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 220,
                              height: 220,
                              child: CircularProgressIndicator(
                                value: holdController.value,
                                strokeWidth: 6,
                                backgroundColor: Colors.grey.shade300,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.red,
                                ),
                              ),
                            ),
                            Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                color: sosActive
                                    ? Colors.red.shade900
                                    : Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : Text(
                                        sosActive
                                            ? 'HOLD\nTO STOP'
                                            : 'HOLD\nFOR\nSOS',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (sosActive)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.gps_fixed, color: Colors.green),
                  title: Text('SOS is active'),
                  subtitle: Text(
                    'Location updates are running. '
                    'Hold the button again to stop.',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
