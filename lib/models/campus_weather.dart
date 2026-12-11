import 'package:material_ui/material_ui.dart';

/// Strongly typed model representing live campus weather returned by the
/// Open-Meteo REST API (`current` object).
class CampusWeather {
  const CampusWeather({
    required this.temperatureCelsius,
    required this.apparentTemperatureCelsius,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.isDay,
    required this.observedAt,
    required this.timezone,
  });

  final double temperatureCelsius;
  final double apparentTemperatureCelsius;
  final int humidityPercent;
  final double windSpeedKmh;
  final int weatherCode;
  final bool isDay;
  final DateTime observedAt;
  final String timezone;

  factory CampusWeather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Missing "current" weather payload.');
    }

    return CampusWeather(
      temperatureCelsius: _toDouble(current['temperature_2m']),
      apparentTemperatureCelsius: _toDouble(current['apparent_temperature']),
      humidityPercent: _toInt(current['relative_humidity_2m']),
      windSpeedKmh: _toDouble(current['wind_speed_10m']),
      weatherCode: _toInt(current['weather_code']),
      isDay: _toInt(current['is_day']) == 1,
      observedAt: DateTime.tryParse((current['time'] ?? '').toString()) ??
          DateTime.now(),
      timezone: (json['timezone'] ?? 'Local').toString(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Human-readable WMO weather interpretation description.
  String get conditionLabel {
    switch (weatherCode) {
      case 0:
        return isDay ? 'Clear Sky' : 'Clear Night';
      case 1:
        return 'Mainly Clear';
      case 2:
        return 'Partly Cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing Rain';
      case 71:
      case 73:
      case 75:
      case 77:
        return 'Snow';
      case 80:
      case 81:
      case 82:
        return 'Rain Showers';
      case 85:
      case 86:
        return 'Snow Showers';
      case 95:
      case 96:
      case 99:
        return 'Thunderstorm';
      default:
        return 'Moderate Conditions';
    }
  }

  /// Material icon matching the current WMO weather condition.
  IconData get conditionIcon {
    switch (weatherCode) {
      case 0:
      case 1:
        return isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
      case 2:
      case 3:
        return Icons.cloud_rounded;
      case 45:
      case 48:
        return Icons.foggy;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
        return Icons.grain_rounded;
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return Icons.ac_unit_rounded;
      case 95:
      case 96:
      case 99:
        return Icons.thunderstorm_rounded;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }
}
