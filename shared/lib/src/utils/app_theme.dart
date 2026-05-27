import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get trainerTheme {
    return ThemeData(
      primaryColor: const Color(0xFFE50914),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE50914)),
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFE50914),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: _elevatedButtonTheme(const Color(0xFFE50914)),
    );
  }

  static ThemeData get guruTheme {
    return ThemeData(
      primaryColor: const Color(0xFF1769E0),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769E0)),
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1769E0),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: _elevatedButtonTheme(const Color(0xFF1769E0)),
    );
  }

  static const success = Color(0xFF12B76A);
  static const warning = Color(0xFFF79009);
  static const error = Color(0xFFD92D20);

  static const TextTheme _textTheme = TextTheme(
    displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600), // H1
    headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600), // H2
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal), // Body
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal), // Body small
  );

  static ElevatedButtonThemeData _elevatedButtonTheme(Color color) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
