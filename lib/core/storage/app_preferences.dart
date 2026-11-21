import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/app_user.dart';

/// Block 10: небольшие пользовательские настройки хранятся отдельно от SQLite.
class AppPreferences {
  AppPreferences({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  Future<bool> getOnboardingComplete() async {
    return await _preferences.getBool('onboarding_complete') ?? false;
  }

  Future<void> setOnboardingComplete(bool value) {
    return _preferences.setBool('onboarding_complete', value);
  }

  Future<bool> getSeedTripsLoaded() async {
    return await _preferences.getBool('seed_trips_loaded') ?? false;
  }

  Future<void> setSeedTripsLoaded() {
    return _preferences.setBool('seed_trips_loaded', true);
  }

  Future<ThemeMode> getThemeMode() async {
    final value = await _preferences.getString('theme_mode');
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _preferences.setString('theme_mode', mode.name);
  }

  Future<String> getCurrency() async {
    return await _preferences.getString('currency') ?? 'USD';
  }

  Future<void> setCurrency(String currency) {
    return _preferences.setString('currency', currency);
  }

  Future<String> getLastCity() async {
    return await _preferences.getString('last_city') ?? '';
  }

  Future<void> setLastCity(String city) {
    return _preferences.setString('last_city', city);
  }

  Future<AppUser?> getUserSession() async {
    final value = await _preferences.getString('user_session');
    if (value == null) return null;

    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, dynamic>) return null;
      return AppUser(
        uid: decoded['uid'] as String,
        name: decoded['name'] as String,
        email: decoded['email'] as String,
        phone: decoded['phone'] as String? ?? '',
        isGuest: decoded['isGuest'] as bool,
        isRemote: decoded['isRemote'] as bool? ?? false,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> setUserSession(AppUser? user) async {
    if (user == null) {
      await _preferences.remove('user_session');
      return;
    }
    await _preferences.setString(
      'user_session',
      jsonEncode({
        'uid': user.uid,
        'name': user.name,
        'email': user.email,
        'phone': user.phone,
        'isGuest': user.isGuest,
        'isRemote': user.isRemote,
      }),
    );
  }
}
