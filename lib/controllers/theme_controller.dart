import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the selected appearance locally and lets the root app react with Obx.
class ThemeController extends GetxController {
  static const String storageKey = 'afghan_bazar_theme_mode';

  final Rx<ThemeMode> themeMode = Rx<ThemeMode>(ThemeMode.system);
  final SharedPreferences? _preferences;

  ThemeController({SharedPreferences? preferences})
      : _preferences = preferences {
    if (preferences == null) {
      _loadSavedTheme();
    } else {
      _applySavedTheme(preferences);
    }
  }

  bool get isDark => themeMode.value == ThemeMode.dark;

  void _applySavedTheme(SharedPreferences preferences) {
    final savedValue = preferences.getString(storageKey);
    if (savedValue == null) return;

    themeMode.value = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedValue,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> _loadSavedTheme() async {
    try {
      final preferences =
          _preferences ?? await SharedPreferences.getInstance();
      _applySavedTheme(preferences);
    } on Exception {
      // System appearance remains the fallback when storage is unavailable.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    try {
      final preferences =
          _preferences ?? await SharedPreferences.getInstance();
      await preferences.setString(storageKey, mode.name);
    } on Exception {
      // The in-memory appearance still works if device storage is unavailable.
    }
  }

  Future<void> toggleTheme() {
    return setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}
