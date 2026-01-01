import 'package:flutter/material.dart';

class AppTheme {
  // Colors inspired by the screenshot: cream background, deep red, mustard, green
  static const Color cream = Color(0xFFFFF5E6);
  static const Color deepRed = Color(0xFF8B1A1A);
  static const Color mustard = Color(0xFFF0B24A);
  static const Color leafGreen = Color(0xFF4AA958);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color subtleBorder = Color(0xFFE6DCCF);

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        primaryColor: deepRed,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: deepRed,
          primary: deepRed,
          secondary: mustard,
          background: cream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: deepRed,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardColor: cardWhite,
        dividerColor: subtleBorder,
        textTheme: const TextTheme(
          displaySmall: TextStyle(fontWeight: FontWeight.w900, color: deepRed, fontSize: 28),
          headlineSmall: TextStyle(fontWeight: FontWeight.bold, color: deepRed, fontSize: 20),
          titleLarge: TextStyle(fontWeight: FontWeight.bold, color: deepRed),
          bodyMedium: TextStyle(color: Colors.black87),
          bodySmall: TextStyle(color: Colors.black54),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: deepRed,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            backgroundColor: mustard,
            foregroundColor: deepRed,
            side: const BorderSide(color: deepRed, width: 1.6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: deepRed),
        ),
      );
}
