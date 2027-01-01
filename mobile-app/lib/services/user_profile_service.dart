import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UserProfileService {
  UserProfileService._();

  static final UserProfileService instance = UserProfileService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();

    if (!snapshot.exists) {
      return null;
    }

    return snapshot.data();
  }

  Future<bool> needsProfile(User user) async {
    final profile = await getProfile(user.uid);

    return profile == null || profile['profileComplete'] != true;
  }

  Future<void> saveProfile({
    required User user,
    required String fullName,
    required String phoneNumber,
    String emergencyContactName = '',
    String emergencyContactPhone = '',
  }) async {
    final name = fullName.trim();
    final phone = phoneNumber.trim();
    final emergencyName = emergencyContactName.trim();
    final emergencyPhone = emergencyContactPhone.trim();

    if (name.isEmpty || phone.isEmpty) {
      throw ArgumentError('Name and phone number are required.');
    }

    await _users.doc(user.uid).set({
      'uid': user.uid,
      'email': user.email ?? '',
      'fullName': name,
      'phoneNumber': phone,
      'emergencyContactName': emergencyName,
      'emergencyContactPhone': emergencyPhone,
      'profileComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await user.updateDisplayName(name);

    if (emergencyPhone.isNotEmpty) {
      await _storage.write(
        key: 'emergency_contact_phone',
        value: emergencyPhone,
      );
    }
  }
}
