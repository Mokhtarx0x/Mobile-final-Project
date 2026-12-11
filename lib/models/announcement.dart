/// Strongly typed model for campus announcements stored in Firebase
/// Realtime Database under `/announcements/{id}`.
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;

  /// Parses a Realtime Database entry into an [Announcement].
  ///
  /// Handles numeric epoch milliseconds (standard for `ServerValue.timestamp`),
  /// numeric epoch seconds, or ISO-8601 strings in case an announcement is
  /// manually created from the Firebase Console.
  factory Announcement.fromMap(String id, Map<dynamic, dynamic> map) {
    return Announcement(
      id: id,
      title: (map['title'] ?? 'Untitled Announcement').toString(),
      body: (map['body'] ?? '').toString(),
      timestamp: _parseTimestamp(map['timestamp']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'body': body,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  static DateTime _parseTimestamp(dynamic raw) {
    if (raw is int) {
      // Heuristic: values under 1e11 are seconds rather than milliseconds.
      final millis = raw < 100000000000 ? raw * 1000 : raw;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    if (raw is double) {
      final intVal = raw.toInt();
      final millis = intVal < 100000000000 ? intVal * 1000 : intVal;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    if (raw is String) {
      final numeric = int.tryParse(raw.trim());
      if (numeric != null) {
        final millis = numeric < 100000000000 ? numeric * 1000 : numeric;
        return DateTime.fromMillisecondsSinceEpoch(millis);
      }
      final iso = DateTime.tryParse(raw.trim());
      if (iso != null) {
        return iso;
      }
    }
    return DateTime.now();
  }
}
