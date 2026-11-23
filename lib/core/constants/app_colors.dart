import 'package:flutter/material.dart';
import 'app_palette.dart';

class AppColors {
  static AppPalette _palette = AppPalette.light;

  static void applyBrightness(Brightness brightness) {
    _palette = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  }

  static AppPalette get palette => _palette;
  static Brightness get currentBrightness => _palette.brightness;

  static Color get primary => _palette.primary;
  static Color get background => _palette.background;
  static Color get surface => _palette.surface;
  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get border => _palette.border;
  static Color get cardBackground => _palette.cardBackground;
  static Color get brandRed => _palette.brandRed;
  static Color get brandHeader => _palette.brandHeader;
  static Color get brandFixedRed => _palette.brandFixedRed;
  static Color get error => _palette.error;
  static Color get success => _palette.success;
  static Color get divider => _palette.divider;
  static LinearGradient get backgroundGradient => _palette.backgroundGradient;
}
