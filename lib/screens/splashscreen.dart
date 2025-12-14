import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lottie/lottie.dart';

import 'home_screen.dart';
import '../services/location_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;
  final int _minDisplayMillis = 3000;
  late final DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _determinePositionAndNavigate();
  }

  Future<void> _determinePositionAndNavigate() async {
    // First, try cached location
    final cached = await LocationService.getLastCachedLocation();
    if (cached != null && !_navigated) {
      if (!mounted) return;
      await _maybeNavigate(HomeScreen(initialPosition: cached));
      return;
    }

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        // Can't request location; stop here. If there was no cached location,
        // navigate to HomeScreen without position so user can search manually.
        if (!_navigated && mounted) {
          await _maybeNavigate(const HomeScreen());
          return;
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);

      // Cache the fresh position
      await LocationService.cacheLocation(position);

      if (!_navigated && mounted) {
        await _maybeNavigate(HomeScreen(initialPosition: position));
        return;
      }
    } catch (_) {
      // On error, if not navigated yet, go to HomeScreen bare.
      if (!_navigated && mounted) {
        await _maybeNavigate(const HomeScreen());
        return;
      }
    }
  }

  Future<void> _maybeNavigate(Widget page) async {
    final elapsed = DateTime.now().difference(_startTime).inMilliseconds;
    if (elapsed < _minDisplayMillis) {
      await Future.delayed(Duration(milliseconds: _minDisplayMillis - elapsed));
    }
    if (!_navigated && mounted) {
      _navigated = true;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => page,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: Lottie.asset(
                'assets/Weather.json',
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Dimlit Weather', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
