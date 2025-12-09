/// Forecast models representing hourly and daily forecast data from WeatherAPI.
/// WeatherAPI.com provides up to 10 days of forecast data in the free tier.

/// Model for an hourly forecast entry.
class HourlyForecast {
  final DateTime time;
  final double tempC;
  final String conditionText;
  final String conditionIcon; // full URL to icon
  final int humidity;
  final double windKph;
  final double precipitationMm;

  HourlyForecast({
    required this.time,
    required this.tempC,
    required this.conditionText,
    required this.conditionIcon,
    required this.humidity,
    required this.windKph,
    required this.precipitationMm,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    try {
      String conditionIcon = '';
      String conditionText = '';
      
      // Safely parse condition data
      final condition = json['condition'];
      if (condition is Map<String, dynamic>) {
        conditionText = (condition['text'] ?? '') as String;
        var iconValue = condition['icon'];
        if (iconValue is String) {
          conditionIcon = iconValue;
          // Normalize icon URLs from "//" to "https://"
          if (conditionIcon.isNotEmpty && conditionIcon.startsWith('//')) {
            conditionIcon = 'https:' + conditionIcon;
          }
        }
      }

      // Safely parse numeric values with defaults
      var timeValue = json['time'];
      DateTime parsedTime = DateTime.now();
      if (timeValue is String && timeValue.isNotEmpty) {
        try {
          parsedTime = DateTime.parse(timeValue);
        } catch (e) {
          print('Error parsing time: $timeValue - $e');
        }
      }

      var tempValue = json['temp_c'];
      double tempC = 0.0;
      if (tempValue is num) {
        tempC = tempValue.toDouble();
      }

      var humidityValue = json['humidity'];
      int humidity = 0;
      if (humidityValue is num) {
        humidity = humidityValue.toInt();
      }

      var windValue = json['wind_kph'];
      double windKph = 0.0;
      if (windValue is num) {
        windKph = windValue.toDouble();
      }

      var precipValue = json['precip_mm'];
      double precipitationMm = 0.0;
      if (precipValue is num) {
        precipitationMm = precipValue.toDouble();
      }

      return HourlyForecast(
        time: parsedTime,
        tempC: tempC,
        conditionText: conditionText,
        conditionIcon: conditionIcon,
        humidity: humidity,
        windKph: windKph,
        precipitationMm: precipitationMm,
      );
    } catch (e) {
      print('Error parsing HourlyForecast from JSON: $e');
      // Return a default hourly forecast on error
      return HourlyForecast(
        time: DateTime.now(),
        tempC: 0.0,
        conditionText: 'Unknown',
        conditionIcon: '',
        humidity: 0,
        windKph: 0.0,
        precipitationMm: 0.0,
      );
    }
  }

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'temp_c': tempC,
    'condition_text': conditionText,
    'condition_icon': conditionIcon,
    'humidity': humidity,
    'wind_kph': windKph,
    'precip_mm': precipitationMm,
  };
}

/// Model for a daily forecast entry.
class DailyForecast {
  final DateTime date;
  final double maxTempC;
  final double minTempC;
  final double avgTempC;
  final String conditionText;
  final String conditionIcon; // full URL to icon
  final int humidity;
  final double windKph;
  final double precipitationMm;

  DailyForecast({
    required this.date,
    required this.maxTempC,
    required this.minTempC,
    required this.avgTempC,
    required this.conditionText,
    required this.conditionIcon,
    required this.humidity,
    required this.windKph,
    required this.precipitationMm,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    try {
      String conditionIcon = '';
      String conditionText = '';
      
      // Safely parse condition data
      final condition = json['condition'];
      if (condition is Map<String, dynamic>) {
        conditionText = (condition['text'] ?? '') as String;
        var iconValue = condition['icon'];
        if (iconValue is String) {
          conditionIcon = iconValue;
          // Normalize icon URLs from "//" to "https://"
          if (conditionIcon.isNotEmpty && conditionIcon.startsWith('//')) {
            conditionIcon = 'https:' + conditionIcon;
          }
        }
      }

      // Safely parse date
      var dateValue = json['date'];
      DateTime parsedDate = DateTime.now();
      if (dateValue is String && dateValue.isNotEmpty) {
        try {
          parsedDate = DateTime.parse(dateValue);
        } catch (e) {
          print('Error parsing date: $dateValue - $e');
        }
      }

      // Safely parse numeric values with defaults
      var maxValue = json['maxtemp_c'];
      double maxTempC = 0.0;
      if (maxValue is num) {
        maxTempC = maxValue.toDouble();
      }

      var minValue = json['mintemp_c'];
      double minTempC = 0.0;
      if (minValue is num) {
        minTempC = minValue.toDouble();
      }

      var avgValue = json['avgtemp_c'];
      double avgTempC = 0.0;
      if (avgValue is num) {
        avgTempC = avgValue.toDouble();
      }

      var humidityValue = json['avghumidity'];
      int humidity = 0;
      if (humidityValue is num) {
        humidity = humidityValue.toInt();
      }

      var windValue = json['maxwind_kph'];
      double windKph = 0.0;
      if (windValue is num) {
        windKph = windValue.toDouble();
      }

      var precipValue = json['totalprecip_mm'];
      double precipitationMm = 0.0;
      if (precipValue is num) {
        precipitationMm = precipValue.toDouble();
      }

      return DailyForecast(
        date: parsedDate,
        maxTempC: maxTempC,
        minTempC: minTempC,
        avgTempC: avgTempC,
        conditionText: conditionText,
        conditionIcon: conditionIcon,
        humidity: humidity,
        windKph: windKph,
        precipitationMm: precipitationMm,
      );
    } catch (e) {
      print('Error parsing DailyForecast from JSON: $e');
      // Return a default daily forecast on error
      return DailyForecast(
        date: DateTime.now(),
        maxTempC: 0.0,
        minTempC: 0.0,
        avgTempC: 0.0,
        conditionText: 'Unknown',
        conditionIcon: '',
        humidity: 0,
        windKph: 0.0,
        precipitationMm: 0.0,
      );
    }
  }

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'max_temp_c': maxTempC,
    'min_temp_c': minTempC,
    'avg_temp_c': avgTempC,
    'condition_text': conditionText,
    'condition_icon': conditionIcon,
    'humidity': humidity,
    'wind_kph': windKph,
    'precip_mm': precipitationMm,
  };
}

/// Container for forecast data including hourly and daily forecasts.
class ForecastData {
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  ForecastData({
    required this.hourly,
    required this.daily,
  });
}
