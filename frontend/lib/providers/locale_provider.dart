import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Provider that reads the SharedPreferences instance
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

// A simple Notifier for Locale that writes to SharedPreferences
class LocaleNotifier extends Notifier<Locale> {
  static const _localeKey = 'app_locale';

  @override
  Locale build() {
    _loadLocale();
    return const Locale('en');
  }

  void _loadLocale() {
    final prefs = ref.read(sharedPreferencesProvider);
    final languageCode = prefs.getString(_localeKey);
    state = Locale(languageCode ?? 'en');
  }

  Future<void> setLocale(String languageName) async {
    String langCode = 'en';
    switch (languageName) {
      case 'Hindi':
        langCode = 'hi';
        break;
      // Add more language mappings here if needed
      default:
        langCode = 'en';
    }

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_localeKey, langCode);
    state = Locale(langCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(() {
  return LocaleNotifier();
});
