import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';

import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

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
  final Position? initialPosition;

  const HomeScreen({super.key, this.initialPosition});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _weatherService = WeatherService();
  final _nlpService = NlpService();
  String? _cityName;
  Position? _lastPosition;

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

  @override
  void initState() {
    super.initState();
    if (widget.initialPosition != null) {
      _loadWeatherByPosition(widget.initialPosition!);
    }
  }

  /// Load weather and forecast using a `Position` (lat,lon).
  Future<void> _loadWeatherByPosition(Position position) async {
    final lat = position.latitude;
    final lon = position.longitude;
    final query = '\$lat,\$lon';

    setState(() {
      _isLoadingWeather = true;
      _isLoadingForecast = true;
      _weatherError = null;
      _forecastError = null;
      _summary = null;
      _weather = null;
      _forecastData = null;
      _cityName = null;
    });

    try {
      final city = await LocationService.getCityFromCoordinates(lat, lon);
      setState(() => _cityName = city);

    setState(() => _lastPosition = position);

      final weather = await _weatherService.fetchCurrentWeather(query);
      setState(() {
        _weather = weather;
        _isLoadingWeather = false;
      });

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
      // Update displayed city when searching by name
      setState(() {
        _cityName = weather.city;
        _lastPosition = null;
      });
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Dimlit Weather'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return IconButton(
                  icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                  onPressed: () => themeProvider.toggleTheme(),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
          children: [
            CitySearchBar(controller: _controller, onSearch: _search),
            const SizedBox(height: 16),
            if (_cityName != null || _lastPosition != null) ...[
              Text(
                'Location: ${_cityName ?? 'Unknown'}${_lastPosition != null ? ' — ${_lastPosition!.latitude.toStringAsFixed(4)}, ${_lastPosition!.longitude.toStringAsFixed(4)}' : ''}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
            ],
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
      ),
    );
  }
}
