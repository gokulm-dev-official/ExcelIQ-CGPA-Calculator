import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/hive_service.dart';
import '../../core/theme/color_tokens.dart';
import '../../core/theme/app_theme.dart';

// Theme mode provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_loadInitialTheme());

  static ThemeMode _loadInitialTheme() {
    final saved = HiveService.getThemeMode();
    switch (saved) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.dark;
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    final modeStr = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    HiveService.saveThemeMode(modeStr);
  }

  void toggleTheme() {
    if (state == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }
}

// Accent color provider
final accentColorProvider = StateNotifierProvider<AccentColorNotifier, int>(
  (ref) => AccentColorNotifier(),
);

class AccentColorNotifier extends StateNotifier<int> {
  AccentColorNotifier() : super(HiveService.getAccentColor());

  void setAccentColor(int index) {
    state = index;
    HiveService.saveAccentColor(index);
  }

  Color get color => AppColors.accentPresets[state];
}

// Combined theme data provider
final themeDataProvider = Provider<ThemeData>((ref) {
  final themeMode = ref.watch(themeModeProvider);
  final accentIndex = ref.watch(accentColorProvider);
  final accentColor = AppColors.accentPresets[accentIndex];

  if (themeMode == ThemeMode.light) {
    return AppTheme.lightTheme(accentColor: accentColor);
  }
  return AppTheme.darkTheme(accentColor: accentColor);
});

final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(themeModeProvider) == ThemeMode.dark;
});
