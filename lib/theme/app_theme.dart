import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette
  static const Color primaryColor = Color(0xFF234CA6); // rgb(35,76,166)
  static const Color darkBackground = Color(0xFF101326); // rgb(16,19,38)
  static const Color accentColor = Color(0xFFF4C542);

  // Accent Color Options
  static const List<AccentColorOption> accentColors = [
    AccentColorOption(
      name: 'Gold',
      color: Color(0xFFF4C542),
      description: 'Warm and energetic',
    ),
    AccentColorOption(
      name: 'Green',
      color: Color(0xFF4CAF50),
      description: 'Fresh and natural',
    ),
    AccentColorOption(
      name: 'Orange',
      color: Color(0xFFFF9800),
      description: 'Vibrant and creative',
    ),
    AccentColorOption(
      name: 'Pink',
      color: Color(0xFFE91E63),
      description: 'Bold and modern',
    ),
    AccentColorOption(
      name: 'Cyan',
      color: Color(0xFF00BCD4),
      description: 'Cool and refreshing',
    ),
    AccentColorOption(
      name: 'Purple',
      color: Color(0xFF9C27B0),
      description: 'Elegant and premium',
    ),
    AccentColorOption(
      name: 'Black',
      color: Color(0xFF000000),
      description: 'Classic and bold',
    ),
    AccentColorOption(
      name: 'White',
      color: Color(0xFFFFFFFF),
      description: 'Clean and minimal',
    ),
    AccentColorOption(
      name: 'Dark Purple',
      color: Color(0xFF6A1B9A),
      description: 'Deep and mysterious',
    ),
  ];

  static Color getAccentColor(int index) {
    if (index >= 0 && index < accentColors.length) {
      return accentColors[index].color;
    }
    return accentColor; // Default
  }

  // Animation Durations
  static const Duration fastDuration = Duration(milliseconds: 160);
  static const Duration normalDuration = Duration(milliseconds: 280);
  static const Duration slowDuration = Duration(milliseconds: 420);

  // Animation Curves
  static const Curve entranceCurve = Curves.easeOutCubic;
  static const Curve toggleCurve = Curves.easeInOut;
  static const Curve playfulCurve = Curves.elasticOut;

  static ThemeData getLightTheme([Color? accent]) {
    final accentColor = accent ?? AppTheme.accentColor;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        secondary: accentColor,
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[100],
      ),
    );
  }

  static ThemeData getDarkTheme([Color? accent]) {
    final accentColor = accent ?? AppTheme.accentColor;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        primary: primaryColor,
        secondary: accentColor,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        color: const Color(0xFF1A1F3A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: const Color(0xFF1A1F3A),
      ),
    );
  }

  // Legacy getters for backward compatibility
  static ThemeData get lightTheme => getLightTheme();
  static ThemeData get darkTheme => getDarkTheme();

  static BoxDecoration get gradientBackground => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [darkBackground, primaryColor],
          stops: const [0.0, 1.0],
        ),
      );
}

class AccentColorOption {
  final String name;
  final Color color;
  final String description;

  const AccentColorOption({
    required this.name,
    required this.color,
    required this.description,
  });
}

