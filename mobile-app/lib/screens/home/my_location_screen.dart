import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class MyLocationScreen extends StatefulWidget {
  const MyLocationScreen({super.key});
  @override
  State<MyLocationScreen> createState() => _MyLocationScreenState();
}

class _MyLocationScreenState extends State<MyLocationScreen> {
  String status = 'Fetching location...';
  Position? position;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Future<void> getLocation() async {
    setState(() => status = 'Checking permission...');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => status = 'Location permission denied.');
      return;
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        position = pos;
        status = 'Location found';
      });
    } catch (e) {
      setState(() => status = 'Error getting location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Location')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, size: 60, color: Colors.blue),
            const SizedBox(height: 20),
            Text(status, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            if (position != null) ...[
              Text('Latitude: ${position!.latitude}'),
              Text('Longitude: ${position!.longitude}'),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: getLocation,
              child: const Text('Refresh Location'),
            ),
          ],
        ),
      ),
    );
  }
}
