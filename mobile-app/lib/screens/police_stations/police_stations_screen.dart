import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class PoliceStation {
  final String name;
  final double lat;
  final double lng;
  final String phone;
  final String address;

  const PoliceStation({
    required this.name,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.address,
  });
}

// Curated real police stations — Vellore district.
// Extend this list with more stations/districts as needed.
const List<PoliceStation> _stations = [
  PoliceStation(
    name: 'Vellore Town Police Station',
    lat: 12.9165,
    lng: 79.1325,
    phone: '04162-220700',
    address: 'Officers Line, Vellore',
  ),
  PoliceStation(
    name: 'Katpadi Police Station',
    lat: 12.9698,
    lng: 79.1444,
    phone: '04162-243100',
    address: 'Katpadi, Vellore',
  ),
  PoliceStation(
    name: 'Gandhi Nagar Police Station',
    lat: 12.9246,
    lng: 79.1462,
    phone: '04162-232100',
    address: 'Gandhi Nagar, Vellore',
  ),
  PoliceStation(
    name: 'Sathuvachari Police Station',
    lat: 12.9430,
    lng: 79.1198,
    phone: '04162-267100',
    address: 'Sathuvachari, Vellore',
  ),
  PoliceStation(
    name: 'Vellore All Women Police Station',
    lat: 12.9186,
    lng: 79.1338,
    phone: '04162-225100',
    address: 'Near District Collectorate, Vellore',
  ),
  PoliceStation(
    name: 'Bagayam Police Station',
    lat: 12.9515,
    lng: 79.1502,
    phone: '04162-241100',
    address: 'Bagayam, Vellore',
  ),
];

class PoliceStationsScreen extends StatefulWidget {
  const PoliceStationsScreen({super.key});

  @override
  State<PoliceStationsScreen> createState() => _PoliceStationsScreenState();
}

class _PoliceStationsScreenState extends State<PoliceStationsScreen> {
  bool _loading = true;
  String? _error;
  List<MapEntry<PoliceStation, double>> _sorted = [];

  @override
  void initState() {
    super.initState();
    _loadNearest();
  }

  // Haversine formula — distance in km between two lat/lng points
  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371.0; // Earth radius in km
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (pi / 180);

  Future<void> _loadNearest() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error = 'Location services are disabled. Please enable GPS.';
          _loading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _error = 'Location permission denied.';
            _loading = false;
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _error =
              'Location permission permanently denied. Enable it in app settings.';
          _loading = false;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final withDistance = _stations
          .map(
            (s) => MapEntry(
              s,
              _haversineKm(pos.latitude, pos.longitude, s.lat, s.lng),
            ),
          )
          .toList();
      withDistance.sort((a, b) => a.value.compareTo(b.value));

      setState(() {
        _sorted = withDistance;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not get location: $e';
        _loading = false;
      });
    }
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _navigate(PoliceStation s) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${s.lat},${s.lng}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Police Stations')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadNearest,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              itemCount: _sorted.length,
              itemBuilder: (context, i) {
                final s = _sorted[i].key;
                final dist = _sorted[i].value;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.local_police, color: Colors.blue),
                    title: Text(s.name),
                    subtitle: Text(
                      '${s.address}\n${dist.toStringAsFixed(2)} km away',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.call,
                            color: Colors.green,
                            size: 22,
                          ),
                          onPressed: () => _call(s.phone),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.directions,
                            color: Colors.deepPurple,
                            size: 22,
                          ),
                          onPressed: () => _navigate(s),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
