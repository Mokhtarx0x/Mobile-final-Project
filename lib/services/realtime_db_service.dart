import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../models/announcement.dart';

/// Service managing live campus announcements in Firebase Realtime Database
/// under `/announcements`.
class RealtimeDbService {
  RealtimeDbService({FirebaseDatabase? database})
      : _database = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _database;

  static final StreamController<List<Announcement>>
      _demoAnnouncementsController =
      StreamController<List<Announcement>>.broadcast();
  static final List<Announcement> _demoAnnouncements = <Announcement>[
    Announcement(
      id: 'demo-announcement-1',
      title: 'Welcome to Smart Campus',
      body:
          'This is a demo announcement. Add, edit, or delete posts to test the live announcements environment.',
      timestamp: DateTime(2026, 12, 10, 9),
    ),
  ];

  bool get _isDemoMode =>
      _database.app.options.apiKey.startsWith('YOUR_') ||
      _database.app.options.projectId.startsWith('your-');

  DatabaseReference get _announcementsRef => _database.ref('announcements');

  /// Live stream of campus announcements sorted newest-first.
  ///
  /// Updates instantaneously whenever items are added, edited, or deleted
  /// either inside the app or directly in the Firebase Console.
  Stream<List<Announcement>> watchAnnouncements() {
    if (_isDemoMode) {
      _demoAnnouncementsController.add(
        List<Announcement>.of(_demoAnnouncements),
      );
      return _demoAnnouncementsController.stream;
    }
    return _announcementsRef.onValue.map((event) {
      final raw = event.snapshot.value;
      if (raw == null) {
        return const <Announcement>[];
      }

      final items = <Announcement>[];
      if (raw is Map<dynamic, dynamic>) {
        raw.forEach((key, value) {
          if (value is Map<dynamic, dynamic>) {
            items.add(Announcement.fromMap(key.toString(), value));
          }
        });
      } else if (raw is List<dynamic>) {
        // Defensive handling in case Firebase Console creates sequential integer keys.
        for (var i = 0; i < raw.length; i++) {
          final value = raw[i];
          if (value is Map<dynamic, dynamic>) {
            items.add(Announcement.fromMap(i.toString(), value));
          }
        }
      }

      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return items;
    });
  }

  /// Pushes a new campus announcement with a server-side timestamp.
  Future<void> addAnnouncement({
    required String title,
    required String body,
  }) async {
    if (_isDemoMode) {
      _demoAnnouncements.insert(
        0,
        Announcement(
          id: 'demo-announcement-${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          body: body,
          timestamp: DateTime.now(),
        ),
      );
      _demoAnnouncementsController
          .add(List<Announcement>.of(_demoAnnouncements));
      return;
    }
    await _announcementsRef.push().set(<String, dynamic>{
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': ServerValue.timestamp,
    });
  }

  /// Updates an existing announcement's title and body.
  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    if (_isDemoMode) {
      final index = _demoAnnouncements.indexWhere((item) => item.id == id);
      if (index != -1) {
        final item = _demoAnnouncements[index];
        _demoAnnouncements[index] = Announcement(
          id: item.id,
          title: title,
          body: body,
          timestamp: item.timestamp,
        );
        _demoAnnouncementsController
            .add(List<Announcement>.of(_demoAnnouncements));
      }
      return;
    }
    await _announcementsRef.child(id).update(<String, dynamic>{
      'title': title.trim(),
      'body': body.trim(),
    });
  }

  /// Permanently removes an announcement by its Realtime Database key.
  Future<void> deleteAnnouncement(String id) async {
    if (_isDemoMode) {
      _demoAnnouncements.removeWhere((item) => item.id == id);
      _demoAnnouncementsController
          .add(List<Announcement>.of(_demoAnnouncements));
      return;
    }
    await _announcementsRef.child(id).remove();
  }
}
