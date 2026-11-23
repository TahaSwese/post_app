import 'package:flutter/material.dart';

class AppPalette {
  final Brightness brightness;
  final Color primary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color cardBackground;
  final Color brandRed;
  final Color brandHeader;
  final Color brandFixedRed;
  final Color error;
  final Color success;
  final Color divider;
  final LinearGradient backgroundGradient;

  const AppPalette({
    required this.brightness,
    required this.primary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.cardBackground,
    required this.brandRed,
    required this.brandHeader,
    required this.brandFixedRed,
    required this.error,
    required this.success,
    required this.divider,
    required this.backgroundGradient,
  });

  static const light = AppPalette(
    brightness: Brightness.light,
    primary: Color(0xFF1E88E5),
    background: Color(0xFFF8F9FA),
    surface: Colors.white,
    textPrimary: Color(0xFF1A1A1A),
    textSecondary: Color(0xFF757575),
    border: Color(0xFFE0E0E0),
    cardBackground: Colors.white,
    brandRed: Color(0xFFE53935),
    brandHeader: Color(0xFFD32F2F),
    brandFixedRed: Color(0xFFE53935),
    error: Color(0xFFD32F2F),
    success: Color(0xFF388E3C),
    divider: Color(0xFFEEEEEE),
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF8F9FA), Color(0xFFE9ECEF)],
    ),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    primary: Color(0xFF1F74AE),
    background: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA0A0A0),
    border: Color(0xFF2C2C2C),
    cardBackground: Color(0xFF1E1E1E),
    brandRed: Color(0xFF1F74AE),
    brandHeader: Color(0xFF0F172A),
    brandFixedRed: Color(0xFFE53935),
    error: Color(0xFFEF5350),
    success: Color(0xFF4CAF50),
    divider: Color(0xFF2C2C2C),
    backgroundGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
    ),
  );
}
