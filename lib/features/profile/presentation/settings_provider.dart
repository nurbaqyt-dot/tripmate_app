import 'package:flutter/material.dart';

import '../../../core/storage/app_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._preferences);

  final AppPreferences _preferences;
  ThemeMode _themeMode = ThemeMode.system;
  String _currency = 'USD';
  String _lastCity = '';
  bool _hasCompletedOnboarding = false;
  bool _isLoaded = false;

  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;
  String get lastCity => _lastCity;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    try {
      _themeMode = await _preferences.getThemeMode();
      _currency = await _preferences.getCurrency();
      _lastCity = await _preferences.getLastCity();
      _hasCompletedOnboarding = await _preferences.getOnboardingComplete();
    } on Object catch (error) {
      debugPrint('Couldn’t restore app settings: $error');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  void setThemeMode(ThemeMode themeMode) {
    if (_themeMode == themeMode) return;
    _themeMode = themeMode;
    notifyListeners();
    _persist(_preferences.setThemeMode(themeMode));
  }

  void setCurrency(String currency) {
    if (_currency == currency) return;
    _currency = currency;
    notifyListeners();
    _persist(_preferences.setCurrency(currency));
  }

  void setLastCity(String city) {
    final cleanCity = city.trim();
    if (_lastCity == cleanCity) return;
    _lastCity = cleanCity;
    notifyListeners();
    _persist(_preferences.setLastCity(cleanCity));
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _preferences.setOnboardingComplete(true);
  }

  void _persist(Future<void> write) {
    write.catchError((Object error) {
      debugPrint('Couldn’t persist app settings: $error');
    });
  }
}
