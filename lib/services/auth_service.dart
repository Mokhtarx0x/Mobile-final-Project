import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import 'firestore_service.dart';

/// User-friendly authentication exception mapped from [FirebaseAuthException].
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class CampusUser {
  const CampusUser({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.photoUrl,
  });

  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
}

/// Service wrapping [FirebaseAuth] for email/password authentication and
/// synchronizing newly registered accounts with Cloud Firestore.
class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirestoreService? firestoreService,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestoreService = firestoreService ?? FirestoreService();

  final FirebaseAuth _auth;
  final FirestoreService _firestoreService;
  static const String demoEmail = 'test@campus.edu';
  static const String demoPassword = 'Test1234';
  final StreamController<bool> _demoAuthController =
      StreamController<bool>.broadcast();
  bool get isDemoMode =>
      _auth.app.options.apiKey.startsWith('YOUR_') ||
      _auth.app.options.projectId.startsWith('your-');

  Stream<bool> get demoAuthStateChanges => _demoAuthController.stream;

  CampusUser get demoUser => const CampusUser(
        uid: 'demo-test-user',
        displayName: 'Test Student',
        email: demoEmail,
        photoUrl: '',
      );

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Signs in an existing user with email and password.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (isDemoMode) {
      if (email.trim().toLowerCase() == demoEmail && password == demoPassword) {
        _demoAuthController.add(true);
        return;
      }
      throw const AuthFailure(
        'Use test@campus.edu with password Test1234 in demo mode.',
      );
    }
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(mapAuthErrorCode(e.code, fallback: e.message));
    } catch (_) {
      throw const AuthFailure(
        'Unable to sign in right now. Please check your connection and try again.',
      );
    }
  }

  /// Creates a new Firebase Auth account and provisions the matching
  /// `users/{uid}` document in Cloud Firestore.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String photoUrl = '',
  }) async {
    if (isDemoMode) {
      _demoAuthController.add(true);
      return;
    }
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        final trimmedName = name.trim();
        await user.updateDisplayName(trimmedName);

        final profile = UserProfile(
          uid: user.uid,
          name: trimmedName,
          email: user.email ?? email.trim(),
          photoUrl: photoUrl.trim(),
        );
        await _firestoreService.createUserProfile(profile);
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(mapAuthErrorCode(e.code, fallback: e.message));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Registration could not be completed. Please try again.',
      );
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    if (isDemoMode) {
      _demoAuthController.add(false);
      return;
    }
    await _auth.signOut();
  }

  /// Maps Firebase Auth error codes to clear, actionable user messages.
  static String mapAuthErrorCode(String code, {String? fallback}) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact campus IT support.';
      case 'user-not-found':
        return 'No account was found for that email address.';
      case 'wrong-password':
        return 'Incorrect password. Please double-check and try again.';
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Invalid email or password. Please check your credentials and try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Try signing in instead.';
      case 'weak-password':
        return 'Your password is too weak. Use at least 6 characters with letters and numbers.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Authentication.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes before trying again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'channel-error':
        return 'Please fill in all required fields before submitting.';
      default:
        if (fallback != null && fallback.trim().isNotEmpty) {
          return fallback.trim();
        }
        return 'Authentication failed ($code). Please try again.';
    }
  }
}
