import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../network/api_client.dart';
import '../security/secure_store.dart';

/// Persists runtime appearance (ThemeMode) and UI language (`en` | `id`).
class AppPreferences extends GetxService {
  AppPreferences({
    required SecureStore store,
    required ApiClient apiClient,
  })  : _store = store,
        _apiClient = apiClient;

  static const _kThemeMode = 'pref_theme_mode';
  static const _kLocale = 'pref_locale';

  final SecureStore _store;
  final ApiClient _apiClient;

  final themeMode = ThemeMode.system.obs;
  final locale = const Locale('en').obs;

  Future<void> restore() async {
    final tm = await _store.read(_kThemeMode);
    themeMode.value = switch (tm) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final loc = await _store.read(_kLocale);
    if (loc == 'id' || loc == 'en') {
      locale.value = Locale(loc!);
      _apiClient.setLanguage(loc);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _store.write(_kThemeMode, raw);
    Get.changeThemeMode(mode);
  }

  Future<void> setLocale(String code) async {
    final normalized = code == 'id' ? 'id' : 'en';
    locale.value = Locale(normalized);
    _apiClient.setLanguage(normalized);
    await _store.write(_kLocale, normalized);
    await Get.updateLocale(Locale(normalized));
  }
}
