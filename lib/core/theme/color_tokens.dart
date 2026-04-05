import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF0A0F2E);
  static const Color secondary = Color(0xFF00E5FF);
  static const Color accent = Color(0xFF7C3AED);
  static const Color surface = Color(0xFF111827);
  static const Color background = Color(0xFF060B18);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color gold = Color(0xFFFFD700);

  // Text Colors
  static const Color textPrimary = Color(0xFFF9FAFB);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textSecondary = Color(0xFF9CA3AF);

  // Light Mode
  static const Color lightBackground = Color(0xFFF8FAFF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightPrimaryText = Color(0xFF0A0F2E);
  static const Color lightSecondaryText = Color(0xFF4B5563);
  static const Color lightMuted = Color(0xFF9CA3AF);

  // Glassmorphism
  static const Color glassWhite = Color(0x14FFFFFF);
  static const Color glassBorder = Color(0x3300E5FF);
  static const Color glassBorderLight = Color(0x33FFFFFF);

  // CGPA Color Coding
  static Color cgpaColor(double cgpa) {
    if (cgpa >= 9.0) return gold;
    if (cgpa >= 8.0) return secondary;
    if (cgpa >= 7.0) return const Color(0xFF3B82F6);
    if (cgpa >= 6.0) return warning;
    return error;
  }

  // Grade Colors
  static Color gradeColor(String grade) {
    switch (grade) {
      case 'O':
        return gold;
      case 'A+':
        return success;
      case 'A':
        return const Color(0xFF34D399);
      case 'B+':
        return secondary;
      case 'B':
        return const Color(0xFF3B82F6);
      case 'C':
        return warning;
      case 'U':
      case 'SA':
      case 'AB':
        return error;
      default:
        return textMuted;
    }
  }

  // Accent Presets
  static const List<Color> accentPresets = [
    secondary,
    accent,
    gold,
    success,
    error,
  ];

  static const List<String> accentNames = [
    'Cyan',
    'Purple',
    'Gold',
    'Green',
    'Red',
  ];
}
