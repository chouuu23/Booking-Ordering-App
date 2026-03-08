import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  // ✅ DEFAULT TO LIGHT
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  // ================= LOAD SAVED THEME =================
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('theme_mode');

    if (theme == null) {
      // ✅ FIRST APP OPEN → FORCE LIGHT
      _themeMode = ThemeMode.light;
    } else {
      switch (theme) {
        case 'dark':
          _themeMode = ThemeMode.dark;
          break;
        case 'system':
          _themeMode = ThemeMode.system;
          break;
        case 'light':
        default:
          _themeMode = ThemeMode.light;
      }
    }

    notifyListeners();
  }

  // ================= SAVE THEME =================
  Future<void> _saveTheme(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', value);
  }

  // ================= ACTIONS =================
  void setLight() {
    _themeMode = ThemeMode.light;
    _saveTheme('light');
    notifyListeners();
  }

  void setDark() {
    _themeMode = ThemeMode.dark;
    _saveTheme('dark');
    notifyListeners();
  }

  void setSystem() {
    _themeMode = ThemeMode.system;
    _saveTheme('system');
    notifyListeners();
  }
}
