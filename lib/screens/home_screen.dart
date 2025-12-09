import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../models/forecast.dart';
import '../services/weather_service.dart';
import '../services/nlp_service.dart';
import '../utils/formatters.dart';
import '../widgets/search_bar.dart';
import '../widgets/weather_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/hourly_forecast_widget.dart';
import '../widgets/monthly_forecast_widget.dart';

/// Home screen with search bar, current weather card, forecasts, and AI summary card.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _weatherService = WeatherService();
  final _nlpService = NlpService();

  Weather? _weather;
  ForecastData? _forecastData;
  String? _summary;
  bool _isLoadingWeather = false;
  bool _isLoadingForecast = false;
  bool _isLoadingSummary = false;
  String? _weatherError;
  String? _forecastError;
  String? _summaryError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoadingWeather = true;
      _isLoadingForecast = true;
      _isLoadingSummary = false;
      _weatherError = null;
      _forecastError = null;
      _summaryError = null;
      _summary = null;
      _weather = null;
      _forecastData = null;
    });

    try {
      // Fetch current weather
      final weather = await _weatherService.fetchCurrentWeather(query);
      setState(() {
        _weather = weather;
        _isLoadingWeather = false;
      });

      // Fetch forecast data in parallel with summary
      try {
        final forecast = await _weatherService.fetchForecast(query);
        setState(() {
          _forecastData = forecast;
          _isLoadingForecast = false;
        });
      } catch (e) {
        setState(() {
          _forecastError = e.toString();
          _isLoadingForecast = false;
        });
      }
    } catch (e) {
      setState(() {
        _weatherError = e.toString();
        _isLoadingWeather = false;
        _isLoadingForecast = false;
      });
    }
  }

  /// Generate AI summary for the current weather.
  Future<void> _generateSummary() async {
    if (_weather == null) return;

    setState(() {
      _isLoadingSummary = true;
      _summaryError = null;
      _summary = null;
    });

    try {
      final raw = buildRawWeatherText(_weather!);
      final summary = await _nlpService.summarize(raw);
      setState(() {
        _summary = summary;
        _isLoadingSummary = false;
      });
    } catch (e) {
      setState(() {
        _summaryError = e.toString();
        _isLoadingSummary = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather + AI Summary')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CitySearchBar(controller: _controller, onSearch: _search),
            const SizedBox(height: 16),
            if (_isLoadingWeather) const LinearProgressIndicator(),
            if (_weatherError != null) ...[
              Text('Error: $_weatherError', style: const TextStyle(color: Colors.red)),
            ],
            if (_weather != null) ...[
              WeatherCard(weather: _weather!),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Hourly forecast widget - only show after search
                    if (_weather != null) ...[
                      HourlyForecastWidget(
                        hourlyForecasts: _forecastData?.hourly ?? [],
                        isLoading: _isLoadingForecast,
                        error: _forecastError ?? '',
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Monthly (daily) forecast widget - only show after search
                    if (_weather != null) ...[
                      MonthlyForecastWidget(
                        dailyForecasts: _forecastData?.daily ?? [],
                        isLoading: _isLoadingForecast,
                        error: _forecastError ?? '',
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Summarize Weather button
                    if (_weather != null) ...[
                      ElevatedButton.icon(
                        onPressed: _generateSummary,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Summarized Weather'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // AI Summary card
                    if (_weather != null) ...[
                      SummaryCard(
                        summary: _summary,
                        isLoading: _isLoadingSummary,
                        error: _summaryError,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
