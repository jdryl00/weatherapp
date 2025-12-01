import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/nlp_service.dart';
import '../utils/formatters.dart';
import '../widgets/search_bar.dart';
import '../widgets/weather_card.dart';
import '../widgets/summary_card.dart';

/// Home screen with search bar, current weather card, and AI summary card.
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
  String? _summary;
  bool _isLoadingWeather = false;
  bool _isLoadingSummary = false;
  String? _weatherError;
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
      _isLoadingSummary = false;
      _weatherError = null;
      _summaryError = null;
      _summary = null;
      _weather = null;
    });

    try {
      final weather = await _weatherService.fetchCurrentWeather(query);
      setState(() {
        _weather = weather;
        _isLoadingWeather = false;
      });

      // Now request AI summary built from the weather data.
      setState(() => _isLoadingSummary = true);

      final raw = buildRawWeatherText(weather);
      try {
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
    } catch (e) {
      setState(() {
        _weatherError = e.toString();
        _isLoadingWeather = false;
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
                child: SummaryCard(
                  summary: _summary,
                  isLoading: _isLoadingSummary,
                  error: _summaryError,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
