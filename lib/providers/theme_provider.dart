import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Dark theme data (purple/pink gradient design)
  static ThemeData get darkThemeData {
    final base = ThemeData.dark();
    const Color primary = Color(0xFF5936B4);
    const Color accent = Color(0xFFC427FB);
    const Color cardBg = Color(0xFF2B2645);
    const Color textColor = Color(0xFFFFFFFF);

    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: accent,
        background: const Color(0xFF1C1B33),
      ),
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: base.textTheme.apply(bodyColor: textColor, displayColor: textColor),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: accent, width: 2),
        ),
      ),
      dialogTheme: const DialogThemeData(backgroundColor: cardBg),
    );
  }

  // Light theme data (white/grey gradient design)
  static ThemeData get lightThemeData {
    final base = ThemeData.light();
    const Color primary = Color(0xFF444444);
    const Color accent = Color(0xFF6B6BFF);
    const Color cardBg = Color(0xFFF8F8F8);
    const Color textColor = Color(0xFF000000);

    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: accent,
        background: const Color(0xFFFFFFFF),
      ),
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: base.textTheme.apply(bodyColor: textColor, displayColor: textColor),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: const Color.fromARGB(255, 107, 107, 255).withOpacity(0.5), width: 1),
        ),
      ),
      dialogTheme: const DialogThemeData(backgroundColor: cardBg),
    );
  }

  // Gradients for backgrounds
  LinearGradient get backgroundGradient => _isDarkMode ? _darkGradient : _lightGradient;

  static const LinearGradient _darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A004D), Color(0xFF6B0099)],
  );

  static const LinearGradient _lightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFE0E0E0)],
  );
}
