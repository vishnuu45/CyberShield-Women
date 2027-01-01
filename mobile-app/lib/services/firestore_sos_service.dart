import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreSosService {
  final _db = FirebaseFirestore.instance;
  String? _currentHistoryDocId;

  Future<void> startSos(double lat, double lng) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await _db.collection('sos_alerts').doc(uid).set({
      'uid': uid,
      'latitude': lat,
      'longitude': lng,
      'status': 'ACTIVE',
      'startedAt': FieldValue.serverTimestamp(),
    });

    final historyDoc = await _db.collection('sos_history').add({
      'uid': uid,
      'latitude': lat,
      'longitude': lng,
      'status': 'ACTIVE',
      'startedAt': FieldValue.serverTimestamp(),
    });
    _currentHistoryDocId = historyDoc.id;
  }

  Future<void> updateLocation(double lat, double lng) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db.collection('sos_alerts').doc(uid).update({
      'latitude': lat,
      'longitude': lng,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> stopSos() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db.collection('sos_alerts').doc(uid).update({'status': 'RESOLVED'});

    if (_currentHistoryDocId != null) {
      await _db.collection('sos_history').doc(_currentHistoryDocId).update({
        'status': 'RESOLVED',
        'resolvedAt': FieldValue.serverTimestamp(),
      });
      _currentHistoryDocId = null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchHistory() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await _db
        .collection('sos_history')
        .where('uid', isEqualTo: uid)
        .get();

    final docs = snapshot.docs.map((d) => d.data()).toList();
    // Sort client-side by startedAt descending — avoids needing a
    // Firestore composite index for a combined where + orderBy query.
    docs.sort((a, b) {
      final aTime = a['startedAt'] as Timestamp?;
      final bTime = b['startedAt'] as Timestamp?;
      if (aTime == null || bTime == null) return 0;
      return bTime.compareTo(aTime);
    });
    return docs;
  }
}
