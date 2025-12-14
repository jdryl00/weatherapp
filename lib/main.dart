import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'screens/splashscreen.dart';
import 'providers/theme_provider.dart';

/// Entry point for the Weather + AI Summary app.
void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => ThemeProvider(),
    child: const MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // When app returns to foreground, show the animated loading splash.
      // Use push so the SplashScreen will navigate onward when ready.
      _navigatorKey.currentState?.push(MaterialPageRoute(
        builder: (_) => const SplashScreen(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Dimilit Weather',
      theme: themeProvider.isDarkMode ? ThemeProvider.darkThemeData : ThemeProvider.lightThemeData,
      // Put a responsive gradient background behind all routes
      builder: (context, child) => Container(
        decoration: BoxDecoration(gradient: themeProvider.backgroundGradient),
        child: child,
      ),
      home: const SplashScreen(),
    );
  }
}



