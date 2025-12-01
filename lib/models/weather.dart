/// Weather model representing the subset of WeatherAPI response used by the app.
class Weather {
  final String city;
  final double tempC;
  final String conditionText;
  final String conditionIcon; // full URL to icon
  final int humidity;
  final double windKph;

  Weather({
    required this.city,
    required this.tempC,
    required this.conditionText,
    required this.conditionIcon,
    required this.humidity,
    required this.windKph,
  });

  /// Build a short textual representation of the weather suitable for sending
  /// to the summarization API.
  String toRawText() {
    return 'Weather in $city: $conditionText, temperature ${tempC.toStringAsFixed(1)} °C, humidity $humidity%, wind ${windKph.toStringAsFixed(1)} kph.';
  }

  factory Weather.fromJson(Map<String, dynamic> json) {
    // JSON coming from WeatherAPI: { location: {name}, current: {temp_c, condition: {text, icon}, humidity, wind_kph} }
    final location = json['location'] as Map<String, dynamic>?;
    final current = json['current'] as Map<String, dynamic>?;

    final city = location != null && location['name'] != null ? location['name'] as String : 'Unknown';

    final tempC = current != null && current['temp_c'] != null ? (current['temp_c'] as num).toDouble() : 0.0;

    String conditionText = '';
    String conditionIcon = '';
    if (current != null && current['condition'] != null) {
      final cond = current['condition'] as Map<String, dynamic>;
      conditionText = cond['text'] ?? '';
      conditionIcon = cond['icon'] ?? '';
      // Some icon URLs are returned like "//cdn..." — normalize to https://
      if (conditionIcon.startsWith('//')) {
        conditionIcon = 'https:' + conditionIcon;
      }
    }

    final humidity = current != null && current['humidity'] != null ? (current['humidity'] as num).toInt() : 0;
    final windKph = current != null && current['wind_kph'] != null ? (current['wind_kph'] as num).toDouble() : 0.0;

    return Weather(
      city: city,
      tempC: tempC,
      conditionText: conditionText,
      conditionIcon: conditionIcon,
      humidity: humidity,
      windKph: windKph,
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'temp_c': tempC,
        'condition_text': conditionText,
        'condition_icon': conditionIcon,
        'humidity': humidity,
        'wind_kph': windKph,
      };
}
