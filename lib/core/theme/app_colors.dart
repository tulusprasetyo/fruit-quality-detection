import 'package:flutter/material.dart';

/// Color palette untuk aplikasi deteksi kualitas buah
/// Menggunakan palet Clean-Professional: Steel Blue + Sand
/// Hindari hijau dan ungu sesuai requirement
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2B6CB0); // Steel Blue
  static const Color primaryLight = Color(0xFF3A7BB8);
  static const Color primaryDark = Color(0xFF1A4A85);

  // Accent Colors
  static const Color accent = Color(0xFFE6C07B); // Sand/Amber
  static const Color accentLight = Color(0xFFFCE4C8);
  static const Color accentDark = Color(0xFFD9A949);

  // Background Colors
  static const Color background = Color(0xFFFFFFFF); // White
  static const Color surface = Color(0xFFF5F5F5); // Light gray
  static const Color surfaceLight = Color(0xFFFAFAFA);
  static const Color surfaceDark = Color(0xFFEEEEEE);

  // Text Colors
  static const Color textPrimary = Color(0xFF222222); // Charcoal
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);
  static const Color textHint = Color(0xFFBBBBBB);

  // Status Colors
  static const Color success =
      Color(0xFF28A745); // Hijau diperbolehkan untuk status
  static const Color warning = Color(0xFFFFC107); // Amber
  static const Color error = Color(0xFFDC3545); // Red
  static const Color info = Color(0xFF17A2B8); // Cyan

  // Overlay & Shadow
  static const Color overlayDark = Color(0x80000000);
  static const Color overlayLight = Color(0x80FFFFFF);
  static const Color shadow = Color(0x1F000000);

  // Fruit Status Colors
  static const Color fresh = Color(0xFF28A745); // Status success
  static const Color ripe = Color(0xFFFFB86B); // Warm orange
  static const Color overripe = Color(0xFFFF6B6B); // Coral red
  static const Color defective = Color(0xFF666666); // Gray
}
