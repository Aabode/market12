import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends GetxController {
  static const String storageKey = 'afghan_bazar_language';
  static const Locale defaultLocale = Locale('fa');
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fa'), // Dari
    Locale('ps'), // Pashto
    Locale('en'), // English
  ];

  final Rx<Locale> locale = Rx<Locale>(defaultLocale);
  final SharedPreferences? _preferences;
  bool _hasUserSelection = false;

  LocaleController({SharedPreferences? preferences})
      : _preferences = preferences {
    if (preferences == null) {
      _loadSavedLocale();
    } else {
      _applySavedLocale(preferences);
    }
  }

  static bool isRtlLanguage(String languageCode) =>
      languageCode == 'fa' || languageCode == 'ps';

  bool get isRtl => isRtlLanguage(locale.value.languageCode);

  void _applySavedLocale(SharedPreferences preferences) {
    final savedLanguage = preferences.getString(storageKey);
    if (savedLanguage == null || _hasUserSelection) return;

    final savedLocale = supportedLocales.firstWhere(
      (item) => item.languageCode == savedLanguage,
      orElse: () => defaultLocale,
    );
    locale.value = savedLocale;
    Get.updateLocale(savedLocale);
  }

  Future<void> _loadSavedLocale() async {
    try {
      final preferences =
          _preferences ?? await SharedPreferences.getInstance();
      _applySavedLocale(preferences);
    } on Exception {
      // Keep the default locale when device storage is unavailable.
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    _hasUserSelection = true;
    final selectedLocale = supportedLocales.firstWhere(
      (item) => item.languageCode == languageCode,
      orElse: () => defaultLocale,
    );

    locale.value = selectedLocale;
    Get.updateLocale(selectedLocale);

    try {
      final preferences =
          _preferences ?? await SharedPreferences.getInstance();
      await preferences.setString(storageKey, selectedLocale.languageCode);
    } on Exception {
      // The in-memory selection still works if persistent storage is unavailable.
    }
  }
}
