import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/campus_weather.dart';

/// User-facing exception thrown when fetching live campus weather fails.
class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fetches live campus weather from the public Open-Meteo REST API using `http`.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Default campus coordinates (Cairo University / Main Campus area).
  static const double campusLatitude = 30.0444;
  static const double campusLongitude = 31.2357;

  static Uri get _forecastUri => Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        <String, String>{
          'latitude': campusLatitude.toString(),
          'longitude': campusLongitude.toString(),
          'current':
              'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day',
          'timezone': 'auto',
        },
      );

  Future<CampusWeather> fetchCampusWeather() async {
    try {
      final response =
          await _client.get(_forecastUri).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'Campus weather service returned an error (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherServiceException(
          'Unexpected response format from the weather service.',
        );
      }

      return CampusWeather.fromJson(decoded);
    } on WeatherServiceException {
      rethrow;
    } on TimeoutException {
      throw const WeatherServiceException(
        'The request timed out. Please check your connection and try again.',
      );
    } on http.ClientException {
      throw const WeatherServiceException(
        'Unable to reach the weather server. Check your internet connection.',
      );
    } on FormatException {
      throw const WeatherServiceException(
        'Received invalid data from the weather service.',
      );
    } catch (_) {
      throw const WeatherServiceException(
        'Something went wrong while loading campus weather.',
      );
    }
  }
}
