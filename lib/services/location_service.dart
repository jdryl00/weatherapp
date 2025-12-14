import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Utility service to handle reverse geocoding and simple location caching.
class LocationService {
  static const _latKey = 'cached_lat';
  static const _lonKey = 'cached_lon';

  /// Returns a human readable city name for the given coordinates, or null.
  static Future<String?> getCityFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;
      final p = placemarks.first;
      return p.locality ?? p.subLocality ?? p.name ?? p.administrativeArea;
    } catch (_) {
      return null;
    }
  }

  /// Cache the given [Position]'s latitude and longitude in shared preferences.
  static Future<void> cacheLocation(Position position) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_latKey, position.latitude);
    await prefs.setDouble(_lonKey, position.longitude);
  }

  /// Returns the last cached location as a [Position], or null if none stored.
  static Future<Position?> getLastCachedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_latKey);
    final lon = prefs.getDouble(_lonKey);
    if (lat == null || lon == null) return null;

    return Position(
      latitude: lat,
      longitude: lon,
      timestamp: DateTime.now(),
      accuracy: 0.0,
      altitude: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      altitudeAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
  }
}
