import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

/// Service managing Cloud Firestore user profile documents under `users/{uid}`.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static final StreamController<UserProfile?> _demoProfileController =
      StreamController<UserProfile?>.broadcast();
  static UserProfile _demoProfile = UserProfile(
    uid: 'demo-test-user',
    name: 'Test Student',
    email: 'test@campus.edu',
    photoUrl: '',
    createdAt: DateTime(2026, 12, 10),
  );

  bool get _isDemoMode =>
      _firestore.app.options.apiKey.startsWith('YOUR_') ||
      _firestore.app.options.projectId.startsWith('your-');

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  /// Creates the initial user profile document on registration.
  Future<void> createUserProfile(UserProfile profile) async {
    if (_isDemoMode) {
      _demoProfile = profile;
      _demoProfileController.add(_demoProfile);
      return;
    }
    await _usersCollection.doc(profile.uid).set(profile.toFirestoreForCreate());
  }

  /// Streams live updates for the signed-in user's profile document.
  Stream<UserProfile?> watchUserProfile(String uid) {
    if (_isDemoMode) {
      _demoProfileController.add(_demoProfile);
      return _demoProfileController.stream;
    }
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return UserProfile.fromFirestore(snapshot);
    });
  }

  /// Updates the editable `name` and `photoUrl` fields for `users/{uid}`.
  ///
  /// Uses `SetOptions(merge: true)` so existing `email` and `createdAt`
  /// fields are preserved, and missing documents recover cleanly.
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String photoUrl,
    String? email,
  }) async {
    if (_isDemoMode) {
      _demoProfile = _demoProfile.copyWith(
        name: name,
        email: email,
        photoUrl: photoUrl,
      );
      _demoProfileController.add(_demoProfile);
      return;
    }
    final payload = <String, dynamic>{
      'name': name.trim(),
      'photoUrl': photoUrl.trim(),
    };

    final docRef = _usersCollection.doc(uid);
    final existing = await docRef.get();
    if (!existing.exists) {
      payload['email'] = email ?? '';
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await docRef.set(payload, SetOptions(merge: true));
  }
}
