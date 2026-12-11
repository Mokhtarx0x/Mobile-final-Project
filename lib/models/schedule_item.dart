import 'package:hive/hive.dart';

/// Days of the week supported by the offline class schedule.
const List<String> kWeekDays = <String>[
  'Saturday',
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
];

/// Locally persisted class schedule entry stored in Hive.
///
/// Uses a manual [ScheduleItemAdapter] so the project compiles immediately
/// without requiring `build_runner` code generation.
class ScheduleItem {
  const ScheduleItem({
    required this.courseName,
    required this.day,
    required this.time,
    required this.room,
  });

  final String courseName;
  final String day;
  final String time;
  final String room;

  ScheduleItem copyWith({
    String? courseName,
    String? day,
    String? time,
    String? room,
  }) {
    return ScheduleItem(
      courseName: courseName ?? this.courseName,
      day: day ?? this.day,
      time: time ?? this.time,
      room: room ?? this.room,
    );
  }

  /// Numeric sort index matching [kWeekDays] so classes sort chronologically.
  int get daySortIndex {
    final index = kWeekDays.indexWhere(
      (d) => d.toLowerCase() == day.trim().toLowerCase(),
    );
    return index == -1 ? kWeekDays.length : index;
  }
}

/// Manual Hive [TypeAdapter] for [ScheduleItem].
class ScheduleItemAdapter extends TypeAdapter<ScheduleItem> {
  @override
  final int typeId = 0;

  @override
  ScheduleItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScheduleItem(
      courseName: (fields[0] as String?) ?? '',
      day: (fields[1] as String?) ?? kWeekDays.first,
      time: (fields[2] as String?) ?? '',
      room: (fields[3] as String?) ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, ScheduleItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.courseName)
      ..writeByte(1)
      ..write(obj.day)
      ..writeByte(2)
      ..write(obj.time)
      ..writeByte(3)
      ..write(obj.room);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScheduleItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
