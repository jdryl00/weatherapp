import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../utils/formatters.dart';

/// Card showing current weather details.
class WeatherCard extends StatelessWidget {
  final Weather weather;

  const WeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    weather.city,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                if (weather.conditionIcon.isNotEmpty)
                  Image.network(
                    weather.conditionIcon,
                    width: 48,
                    height: 48,
                    errorBuilder: (c, e, s) => const SizedBox.shrink(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              formatTemperature(weather.tempC),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(weather.conditionText),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Humidity: ${weather.humidity}%'),
                const SizedBox(width: 16),
                Text('Wind: ${formatWind(weather.windKph)}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
