import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/location_service.dart';

class SafeRouteSimpleScreen extends StatefulWidget {
  const SafeRouteSimpleScreen({super.key});
  @override
  State<SafeRouteSimpleScreen> createState() => _SafeRouteSimpleScreenState();
}

class _Destination {
  final String name;
  final double lat;
  final double lng;
  const _Destination(this.name, this.lat, this.lng);
}

class _SafeRouteSimpleScreenState extends State<SafeRouteSimpleScreen> {
  final LocationService _locationService = LocationService();
  String _status = 'Fetching your location...';
  double? _lat;
  double? _lng;

  static const List<_Destination> _destinations = [
    _Destination('Katpadi Junction Area', 12.9716, 79.1594),
    _Destination('Vellore Bus Stand', 12.9164, 79.1325),
    _Destination('Vellore Railway Station', 12.9584, 79.1378),
  ];

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      final granted = await _locationService.requestPermission();
      if (!granted) {
        setState(() => _status = 'Location permission denied.');
        return;
      }
      final pos = await _locationService.getCurrentLocation();
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _status = 'Location found';
      });
    } catch (e) {
      setState(() => _status = 'Error: $e');
    }
  }

  Future<void> _openRouteTo(_Destination dest) async {
    if (_lat == null || _lng == null) return;
    final url =
        'https://www.google.com/maps/dir/?api=1&origin=$_lat,$_lng&destination=${dest.lat},${dest.lng}&travelmode=driving';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps.')),
        );
      }
    }
  }

  Future<void> _copyLocationToClipboard() async {
    if (_lat == null || _lng == null) return;
    final text = 'My current location: https://maps.google.com/?q=$_lat,$_lng';
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location copied — paste it into WhatsApp, SMS, or any app.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tips = [
      'Prefer main roads with streetlights over shortcuts through alleys.',
      'Share your live location with a trusted contact before walking alone at night.',
      'Stay near populated areas — markets, bus stops, open shops.',
      'Avoid isolated parks or construction areas after dark.',
      'If you feel unsafe, use the SOS button immediately.',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Safe Routes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.my_location, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _lat != null
                        ? 'Current location: ${_lat!.toStringAsFixed(4)}, ${_lng!.toStringAsFixed(4)}'
                        : _status,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _lat == null ? null : _copyLocationToClipboard,
            icon: const Icon(Icons.share_location),
            label: const Text('Share My Location'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Choose a Destination',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ..._destinations.map(
            (dest) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Colors.green),
                title: Text(dest.name),
                trailing: ElevatedButton.icon(
                  onPressed: _lat == null ? null : () => _openRouteTo(dest),
                  icon: const Icon(Icons.directions, size: 18),
                  label: const Text('Route'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Safety Recommendations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...tips.map(
            (tip) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                ),
                title: Text(tip),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
