import 'package:flutter/material.dart';
import 'color_tokens.dart';

class AppGradients {
  AppGradients._();

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.primary, AppColors.background],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cyanGradient = LinearGradient(
    colors: [Color(0xFF00E5FF), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0x1A00E5FF), Color(0x0D7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient splashGlow = RadialGradient(
    colors: [Color(0x4000E5FF), Color(0x0000E5FF), Colors.transparent],
    stops: [0.0, 0.5, 1.0],
    radius: 0.8,
  );

  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [
      Color(0xFF111827),
      Color(0xFF1F2937),
      Color(0xFF111827),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient cgpaGradient(double cgpa) {
    if (cgpa >= 9.0) {
      return goldGradient;
    } else if (cgpa >= 8.0) {
      return cyanGradient;
    } else if (cgpa >= 7.0) {
      return const LinearGradient(
        colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (cgpa >= 6.0) {
      return const LinearGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    return errorGradient;
  }

  // Light mode gradients
  static const LinearGradient lightPrimaryGradient = LinearGradient(
    colors: [Color(0xFFF8FAFF), Color(0xFFEEF2FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient lightCardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF9FAFB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
