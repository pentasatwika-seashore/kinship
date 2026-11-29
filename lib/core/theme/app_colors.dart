import 'package:flutter/material.dart';

/// The single source of truth for colour. Screens never hard-code a hex value.
///
/// Palette: warm cream paper, deep pine for primary actions and a clay accent.
/// It is intentionally low-chroma so product photography stays the hero.
abstract final class AppColors {
  static const Color pine = Color(0xFF1F4B43);
  static const Color pineSoft = Color(0xFF2E6A5E);
  static const Color clay = Color(0xFFD9713F);
  static const Color cream = Color(0xFFFAF7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1C1B1A);
  static const Color muted = Color(0xFF6F6A63);
  static const Color line = Color(0xFFE8E2D8);
  static const Color success = Color(0xFF2F7D5B);
  static const Color warning = Color(0xFF9A6B14);
  static const Color info = Color(0xFF2C6E9B);

  /// 10% pine tint used for selected chips and soft highlights.
  static const Color pineTint = Color(0xFFEAF0EE);
  static const Color clayTint = Color(0xFFFBEDE6);

  static Color statusBackground(Color foreground) => foreground.withAlpha(26);
}
