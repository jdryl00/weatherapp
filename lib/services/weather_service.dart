import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../models/weather.dart';
import '../models/forecast.dart';

/// Service to fetch weather data from WeatherAPI.com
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

  /// Fetch 10-day forecast including hourly and daily data for a given [query].
  /// Returns a [ForecastData] containing hourly and daily forecasts.
  /// WeatherAPI.com provides up to 10 days of forecast data.
  Future<ForecastData> fetchForecast(String query, {int days = 10}) async {
    final uri = Uri.parse('$WEATHER_BASE_URL/forecast.json').replace(queryParameters: {
      'key': WEATHER_API_KEY,
      'q': query,
      'days': days.toString(),
      'aqi': 'no', // Reduce response size
    });

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = json.decode(response.body) as Map<String, dynamic>;
      return _parseForecastData(jsonBody);
    } else {
      // Try to surface an error message from the API JSON if present
      try {
        final Map<String, dynamic> err = json.decode(response.body) as Map<String, dynamic>;
        final message = err['error'] != null && err['error']['message'] != null ? err['error']['message'] : response.reasonPhrase;
        throw Exception('Weather API error: $message');
      } catch (_) {
        throw Exception('Failed to fetch forecast: ${response.statusCode}');
      }
    }
  }

  /// Parse the forecast JSON response into [ForecastData] with hourly and daily forecasts.
  ForecastData _parseForecastData(Map<String, dynamic> json) {
    try {
      final forecastList = json['forecast']?['forecastday'];
      
      if (forecastList is! List<dynamic>) {
        print('Warning: forecastday is not a list or is null');
        return ForecastData(hourly: [], daily: []);
      }
      
      // Extract hourly forecasts from all days
      final hourlyForecasts = <HourlyForecast>[];
      for (final dayForecast in forecastList) {
        if (dayForecast is! Map<String, dynamic>) {
          print('Warning: dayForecast is not a map, skipping');
          continue;
        }
        
        final hourList = dayForecast['hour'];
        if (hourList is! List<dynamic>) {
          print('Warning: hour list is not a list, skipping this day');
          continue;
        }
        
        for (final hour in hourList) {
          if (hour is Map<String, dynamic>) {
            try {
              hourlyForecasts.add(HourlyForecast.fromJson(hour));
            } catch (e) {
              print('Error parsing individual hour: $e');
              // Continue parsing other hours
            }
          }
        }
      }

      // Extract daily forecasts
      final dailyForecasts = <DailyForecast>[];
      for (final dayForecast in forecastList) {
        if (dayForecast is! Map<String, dynamic>) {
          print('Warning: dayForecast is not a map, skipping');
          continue;
        }
        
        final day = dayForecast['day'];
        if (day is Map<String, dynamic>) {
          try {
            dailyForecasts.add(DailyForecast.fromJson(day));
          } catch (e) {
            print('Error parsing daily forecast: $e');
            // Continue parsing other days
          }
        } else {
          print('Warning: day data is not a map or is null');
        }
      }

      return ForecastData(
        hourly: hourlyForecasts,
        daily: dailyForecasts,
      );
    } catch (e) {
      print('Error parsing forecast data: $e');
      return ForecastData(hourly: [], daily: []);
    }
  }
}
