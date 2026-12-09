import 'package:flutter/material.dart';

class AppTheme {
  static const Color navyBg = Color(0xFF0A1622);
  static const Color cardNavy = Color(0xFF132232);
  static const Color cardNavyLight = Color(0xFF1A2D42);
  static const Color emerald = Color(0xFF0F6D45);
  static const Color emeraldBright = Color(0xFF148A58);
  static const Color gold = Color(0xFFE5B84B);
  static const Color goldDark = Color(0xFFC49832);
  static const Color textWhite = Color(0xFFF5F7FA);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color danger = Color(0xFFEF4444);
  static const Color success = Color(0xFF22C55E);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: navyBg,
      primaryColor: emerald,
      colorScheme: const ColorScheme.dark(
        primary: emerald,
        secondary: gold,
        surface: cardNavy,
        error: danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: emerald,
        foregroundColor: textWhite,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: cardNavy,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardNavyLight,
        labelStyle: const TextStyle(color: textMuted, fontSize: 13),
        hintStyle: const TextStyle(color: textMuted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emerald,
          foregroundColor: gold,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
