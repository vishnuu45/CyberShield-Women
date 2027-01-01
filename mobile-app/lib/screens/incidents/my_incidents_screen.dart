import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

class MyIncidentsScreen extends StatefulWidget {
  const MyIncidentsScreen({super.key});
  @override
  State<MyIncidentsScreen> createState() => _MyIncidentsScreenState();
}

class _MyIncidentsScreenState extends State<MyIncidentsScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  List<dynamic> incidents = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchIncidents();
  }

  Future<void> fetchIncidents() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final token = await _authService.getIdToken();
      if (token == null || token.isEmpty) {
        throw Exception('Please sign in again.');
      }
      final data = await _apiService.getMyIncidents(token);
      if (mounted) {
        setState(() {
          incidents = data;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Could not reach backend: $e';
          loading = false;
        });
      }
    }
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'HARASSMENT':
        return Icons.report_problem;
      case 'CYBER_STALKING':
        return Icons.visibility_off;
      case 'PHISHING':
        return Icons.security;
      case 'PHYSICAL_THREAT':
        return Icons.warning_amber;
      default:
        return Icons.info_outline;
    }
  }

  Color _colorFor(String category) {
    switch (category) {
      case 'HARASSMENT':
        return Colors.orange;
      case 'CYBER_STALKING':
        return Colors.purple;
      case 'PHISHING':
        return Colors.indigo;
      case 'PHYSICAL_THREAT':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String? raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('MMM d, yyyy · h:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Incidents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchIncidents,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchIncidents,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
            ? Center(child: Text(error!))
            : incidents.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Center(child: Text('No incidents reported yet.')),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: incidents.length,
                itemBuilder: (context, index) {
                  final incident = incidents[index];
                  final category = incident['category'] ?? 'OTHER';
                  final color = _colorFor(category);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_iconFor(category), color: color),
                      ),
                      title: Text(
                        category,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(incident['description'] ?? ''),
                          const SizedBox(height: 4),
                          Text(
                            _formatDate(incident['createdAt']),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          incident['status'] ?? '',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
