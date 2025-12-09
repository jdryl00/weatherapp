import 'package:flutter/material.dart';
import '../models/forecast.dart';

/// Widget displaying an hourly forecast in a horizontal scrollable list.
/// Shows the next 24 hours of weather data.
class HourlyForecastWidget extends StatelessWidget {
  final List<HourlyForecast> hourlyForecasts;
  final bool isLoading;
  final String? error;

  const HourlyForecastWidget({
    super.key,
    required this.hourlyForecasts,
    required this.isLoading,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (error != null && error!.isNotEmpty) {
      return _buildErrorCard(error!);
    }

    if (isLoading) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            height: 150,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    if (hourlyForecasts.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            height: 150,
            child: Center(
              child: Text('No hourly forecast data available'),
            ),
          ),
        ),
      );
    }

    // Show only the next 24 hours
    final next24Hours = hourlyForecasts.take(24).toList();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Text(
                '24-Hour Forecast',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: next24Hours.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final forecast = next24Hours[index];
                  return _HourlyCard(forecast: forecast);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String errorMessage) {
    return Card(
      elevation: 2,
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          height: 150,
          child: Center(
            child: Text(
              'Error loading hourly forecast: $errorMessage',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual card for an hourly forecast entry.
class _HourlyCard extends StatelessWidget {
  final HourlyForecast forecast;

  const _HourlyCard({required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Time
            Text(
              _formatHour(forecast.time),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Icon
            if (forecast.conditionIcon.isNotEmpty)
              Image.network(
                forecast.conditionIcon,
                width: 32,
                height: 32,
                errorBuilder: (c, e, s) => const Icon(Icons.cloud, size: 32),
              )
            else
              const Icon(Icons.cloud, size: 32),
            // Temperature
            Text(
              '${forecast.tempC.toStringAsFixed(1)}°C',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            // Condition
            Text(
              forecast.conditionText,
              style: const TextStyle(fontSize: 9),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // Humidity
            Text(
              '${forecast.humidity}% RH',
              style: const TextStyle(fontSize: 8, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Format DateTime to hour display (e.g., "2:00 PM").
  String _formatHour(DateTime dateTime) {
    final hour = dateTime.hour % 12;
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : hour;
    return '$displayHour:${dateTime.minute.toString().padLeft(2, '0')} $period';
  }
}
