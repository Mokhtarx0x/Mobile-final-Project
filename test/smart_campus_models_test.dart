import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_campus_app/models/announcement.dart';
import 'package:smart_campus_app/models/schedule_item.dart';
import 'package:smart_campus_app/models/user_profile.dart';
import 'package:smart_campus_app/services/auth_service.dart';
import 'package:smart_campus_app/services/weather_service.dart';

void main() {
  group('UserProfile', () {
    test('computes initials from multi-word and single-word names', () {
      const full = UserProfile(
        uid: 'u1',
        name: 'Sara Ahmed',
        email: 'sara@campus.edu',
        photoUrl: '',
      );
      expect(full.initials, 'SA');

      const single = UserProfile(
        uid: 'u2',
        name: 'Omar',
        email: 'omar@campus.edu',
        photoUrl: '',
      );
      expect(single.initials, 'O');

      const emptyName = UserProfile(
        uid: 'u3',
        name: '  ',
        email: 'mona@campus.edu',
        photoUrl: '',
      );
      expect(emptyName.initials, 'M');
    });
  });

  group('Announcement', () {
    test('parses millisecond, second, and ISO timestamps', () {
      final millis = Announcement.fromMap('a1', {
        'title': 'Exam Hall Update',
        'body': 'Moved to Hall B.',
        'timestamp': 1700000000000,
      });
      expect(millis.id, 'a1');
      expect(millis.title, 'Exam Hall Update');
      expect(millis.timestamp.millisecondsSinceEpoch, 1700000000000);

      final seconds = Announcement.fromMap('a2', {
        'title': 'Library Extended',
        'body': 'Open until 10 PM.',
        'timestamp': 1700000000,
      });
      expect(seconds.timestamp.millisecondsSinceEpoch, 1700000000000);

      final iso = Announcement.fromMap('a3', {
        'title': 'Holiday Notice',
        'body': 'Campus closed Friday.',
        'timestamp': '2026-12-01T09:00:00Z',
      });
      expect(iso.timestamp.toUtc().year, 2026);
    });
  });

  group('ScheduleItem', () {
    test('sorts weekdays according to kWeekDays order', () {
      const sat = ScheduleItem(
        courseName: 'Mobile Computing',
        day: 'Saturday',
        time: '10:00 AM',
        room: 'C-204',
      );
      const wed = ScheduleItem(
        courseName: 'Algorithms',
        day: 'Wednesday',
        time: '12:00 PM',
        room: 'B-101',
      );
      expect(sat.daySortIndex < wed.daySortIndex, isTrue);
    });
  });

  group('AuthService.mapAuthErrorCode', () {
    test('maps common Firebase Auth codes to user-friendly messages', () {
      expect(
        AuthService.mapAuthErrorCode('wrong-password'),
        contains('Incorrect password'),
      );
      expect(
        AuthService.mapAuthErrorCode('email-already-in-use'),
        contains('already exists'),
      );
      expect(
        AuthService.mapAuthErrorCode('weak-password'),
        contains('too weak'),
      );
      expect(
        AuthService.mapAuthErrorCode('invalid-email'),
        contains('valid email'),
      );
    });
  });

  group('WeatherService & CampusWeather', () {
    test('parses valid Open-Meteo JSON payload', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'timezone': 'Africa/Cairo',
            'current': {
              'time': '2026-12-09T14:00',
              'temperature_2m': 23.4,
              'relative_humidity_2m': 48,
              'apparent_temperature': 22.9,
              'weather_code': 1,
              'wind_speed_10m': 11.5,
              'is_day': 1,
            },
          }),
          200,
        );
      });

      final service = WeatherService(client: client);
      final weather = await service.fetchCampusWeather();

      expect(weather.temperatureCelsius, 23.4);
      expect(weather.humidityPercent, 48);
      expect(weather.windSpeedKmh, 11.5);
      expect(weather.conditionLabel, 'Mainly Clear');
    });

    test('throws friendly WeatherServiceException on network failure',
        () async {
      final client = MockClient((_) async {
        throw http.ClientException('No internet');
      });

      final service = WeatherService(client: client);
      expect(
        () => service.fetchCampusWeather(),
        throwsA(isA<WeatherServiceException>()),
      );
    });
  });
}
