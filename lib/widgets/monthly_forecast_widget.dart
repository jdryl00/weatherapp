import 'package:flutter/material.dart';
import '../models/forecast.dart';

/// Widget displaying a daily forecast for up to 10 days.
/// Shows date, high/low temperatures, condition, and other details.
class MonthlyForecastWidget extends StatefulWidget {
  final List<DailyForecast> dailyForecasts;
  final bool isLoading;
  final String? error;

  const MonthlyForecastWidget({
    super.key,
    required this.dailyForecasts,
    required this.isLoading,
    this.error,
  });

  @override
  State<MonthlyForecastWidget> createState() => _MonthlyForecastWidgetState();
}

class _MonthlyForecastWidgetState extends State<MonthlyForecastWidget> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.error != null && widget.error!.isNotEmpty) {
      return _buildErrorCard(widget.error!);
    }

    if (widget.isLoading) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    if (widget.dailyForecasts.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            height: 200,
            child: Center(
              child: Text('No daily forecast data available'),
            ),
          ),
        ),
      );
    }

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
                'Extended Forecast (${widget.dailyForecasts.length} days)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.dailyForecasts.length,
                itemBuilder: (context, index) {
                  final forecast = widget.dailyForecasts[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: _DailyForecastCard(forecast: forecast),
                  );
                },
              ),
            ),
            // Page indicator dots
            if (widget.dailyForecasts.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Center(
                  child: SizedBox(
                    height: 20,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: widget.dailyForecasts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 4),
                      itemBuilder: (context, index) {
                        return _buildPageIndicator(index);
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int index) {
    return AnimatedBuilder(
      animation: _pageController,
      builder: (context, child) {
        final position = _pageController.page ?? 0.0;
        final isCurrent = (position - index).abs() < 1;

        return Container(
          width: isCurrent ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isCurrent ? Colors.blue : Colors.grey.shade300,
          ),
        );
      },
    );
  }

  Widget _buildErrorCard(String errorMessage) {
    return Card(
      elevation: 2,
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          height: 200,
          child: Center(
            child: Text(
              'Error loading extended forecast: $errorMessage',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual card for a daily forecast entry.
class _DailyForecastCard extends StatelessWidget {
  final DailyForecast forecast;

  const _DailyForecastCard({required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date
            Text(
              _formatDate(forecast.date),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Icon
            if (forecast.conditionIcon.isNotEmpty)
              Image.network(
                forecast.conditionIcon,
                width: 48,
                height: 48,
                errorBuilder: (c, e, s) => const Icon(Icons.cloud, size: 48),
              )
            else
              const Icon(Icons.cloud, size: 48),
            const SizedBox(height: 8),
            // Condition text
            Text(
              forecast.conditionText,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            // Temperature range
            Row(
              children: [
                Text(
                  'High: ${forecast.maxTempC.toStringAsFixed(1)}°C',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Text(
                  'Low: ${forecast.minTempC.toStringAsFixed(1)}°C',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Additional details
            Text(
              'Avg: ${forecast.avgTempC.toStringAsFixed(1)}°C | Humidity: ${forecast.humidity}%',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              'Wind: ${forecast.windKph.toStringAsFixed(1)} kph | Rain: ${forecast.precipitationMm.toStringAsFixed(1)}mm',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Format DateTime to a readable date string (e.g., "Mon, Dec 7").
  String _formatDate(DateTime dateTime) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    final dayName = days[dateTime.weekday - 1];
    final monthName = months[dateTime.month - 1];
    
    return '$dayName, ${monthName} ${dateTime.day}';
  }
}
