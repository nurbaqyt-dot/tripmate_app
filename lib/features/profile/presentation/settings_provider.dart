import 'package:flutter/material.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  String _currency = 'USD';

  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;

  void setThemeMode(ThemeMode themeMode) {
    if (_themeMode == themeMode) return;
    _themeMode = themeMode;
    notifyListeners();
    _persist();
  }

  void setCurrency(String currency) {
    if (_currency == currency) return;
    _currency = currency;
    notifyListeners();
    _persist();
  }

  void _persist() {
    // TODO block 10: сохранить настройки через shared_preferences.
  }
}
