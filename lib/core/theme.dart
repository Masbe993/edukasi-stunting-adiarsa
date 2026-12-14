import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary        = Color(0xFF1D9E75); // teal400
  static const Color primaryDark    = Color(0xFF0F6E56); // teal600
  static const Color primaryLight   = Color.fromARGB(255, 135, 188, 170); // teal50
  static const Color primaryBorder  = Color(0xFF9FE1CB); // teal100
  static const Color secondary      = Color(0xFFFF8F00); // tetap
  static const Color background     = Color(0xFFF7F6F2);
  static const Color textPrimary    = Color(0xFF1A1A1A);
  static const Color textSecondary  = Color(0xFF888780);
  static const Color border         = Color(0xFFD3D1C7);

  // Status — disesuaikan ke palet teal
  static const Color statusNormal   = Color(0xFF1D9E75);
  static const Color statusRisk     = Color(0xFFFF8F00); // tetap amber
  static const Color statusStunting = Color(0xFFE24B4A);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: primary, width: 2)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );
}