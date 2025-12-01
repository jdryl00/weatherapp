import '../models/weather.dart';

/// Small helper functions for formatting values in the UI.

String formatTemperature(double celsius) => '${celsius.toStringAsFixed(1)} °C';

String formatWind(double kph) => '${kph.toStringAsFixed(1)} kph';

/// Build a larger raw text description from a [Weather] object that can be
/// fed into the summarization API for best results.
String buildRawWeatherText(Weather w) {
  return 'Current weather for ${w.city}: ${w.conditionText}. The temperature is ${w.tempC.toStringAsFixed(1)} degrees Celsius. Humidity is ${w.humidity} percent and wind speed is ${w.windKph.toStringAsFixed(1)} kilometers per hour.';
}
