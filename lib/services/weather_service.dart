import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/weather.dart';

/// Service to fetch current weather from WeatherAPI.com
class WeatherService {
  /// Fetch current weather for a given [query] (city name or coordinates).
  /// Returns a [Weather] on success or throws an [Exception] on failure.
  Future<Weather> fetchCurrentWeather(String query) async {
    final uri = Uri.parse('$WEATHER_BASE_URL/current.json').replace(queryParameters: {
      'key': WEATHER_API_KEY,
      'q': query,
    });

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = json.decode(response.body) as Map<String, dynamic>;
      // Convert to Weather model
      return Weather.fromJson(jsonBody);
    } else {
      // Try to surface an error message from the API JSON if present
      try {
        final Map<String, dynamic> err = json.decode(response.body) as Map<String, dynamic>;
        final message = err['error'] != null && err['error']['message'] != null ? err['error']['message'] : response.reasonPhrase;
        throw Exception('Weather API error: $message');
      } catch (_) {
        throw Exception('Failed to fetch weather: ${response.statusCode}');
      }
    }
  }
}
