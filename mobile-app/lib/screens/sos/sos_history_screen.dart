import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_sos_service.dart';

class SosHistoryScreen extends StatefulWidget {
  const SosHistoryScreen({super.key});
  @override
  State<SosHistoryScreen> createState() => _SosHistoryScreenState();
}

class _SosHistoryScreenState extends State<SosHistoryScreen> {
  final _sosService = FirestoreSosService();
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _sosService.fetchHistory();
      setState(() {
        _history = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not load history: $e';
        _loading = false;
      });
    }
  }

  String _formatTimestamp(dynamic ts) {
    if (ts is Timestamp) {
      return DateFormat('MMM d, yyyy · h:mm a').format(ts.toDate());
    }
    return 'Pending...';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS History'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!),
              ),
            )
          : _history.isEmpty
          ? const Center(child: Text('No SOS alerts triggered yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final item = _history[index];
                final status = item['status'] ?? 'UNKNOWN';
                final isActive = status == 'ACTIVE';
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(
                      isActive
                          ? Icons.warning_amber
                          : Icons.check_circle_outline,
                      color: isActive ? Colors.red : Colors.green,
                    ),
                    title: Text('SOS ${isActive ? "Active" : "Resolved"}'),
                    subtitle: Text(
                      'Started: ${_formatTimestamp(item['startedAt'])}\n'
                      'Location: ${(item['latitude'] as num?)?.toStringAsFixed(4)}, '
                      '${(item['longitude'] as num?)?.toStringAsFixed(4)}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
