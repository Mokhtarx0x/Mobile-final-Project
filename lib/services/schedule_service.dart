import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/schedule_item.dart';

/// Offline-first CRUD service for the student's class schedule backed by Hive.
///
/// Operates 100% locally with zero network dependency (works in Airplane Mode).
class ScheduleService {
  static const String boxName = 'schedule_box';

  Box<ScheduleItem> get _box => Hive.box<ScheduleItem>(boxName);

  /// Emits whenever schedule entries are added, edited, or deleted locally.
  ValueListenable<Box<ScheduleItem>> listenable() => _box.listenable();

  /// Returns all schedule entries sorted by weekday order, then time, then course.
  List<MapEntry<dynamic, ScheduleItem>> getEntries({String? dayFilter}) {
    final entries = _box.toMap().entries.where((entry) {
      if (dayFilter == null || dayFilter == 'All') return true;
      return entry.value.day.toLowerCase() == dayFilter.toLowerCase();
    }).toList();

    entries.sort((a, b) {
      final dayCompare = a.value.daySortIndex.compareTo(b.value.daySortIndex);
      if (dayCompare != 0) return dayCompare;
      final timeCompare =
          a.value.time.toLowerCase().compareTo(b.value.time.toLowerCase());
      if (timeCompare != 0) return timeCompare;
      return a.value.courseName
          .toLowerCase()
          .compareTo(b.value.courseName.toLowerCase());
    });

    return entries;
  }

  Future<dynamic> addClass(ScheduleItem item) async {
    return _box.add(item);
  }

  Future<void> updateClass(dynamic key, ScheduleItem item) async {
    await _box.put(key, item);
  }

  Future<void> deleteClass(dynamic key) async {
    await _box.delete(key);
  }
}
