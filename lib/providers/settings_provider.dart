import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _keyTheme = 'theme_mode';
  static const String _keyReducedMotion = 'reduced_motion';
  static const String _keyLargeTapTargets = 'large_tap_targets';
  static const String _keyHaptics = 'haptics_enabled';
  static const String _keyAccentColor = 'accent_color';

  ThemeMode _themeMode = ThemeMode.dark;
  bool _reducedMotion = false;
  bool _largeTapTargets = false;
  bool _hapticsEnabled = true;
  int _accentColorIndex = 0; // Default to first color (Yellow/Gold)

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get reducedMotion => _reducedMotion;
  bool get largeTapTargets => _largeTapTargets;
  bool get hapticsEnabled => _hapticsEnabled;
  int get accentColorIndex => _accentColorIndex;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeModeIndex = prefs.getInt(_keyTheme);
      if (themeModeIndex != null) {
        _themeMode = ThemeMode.values[themeModeIndex.clamp(0, ThemeMode.values.length - 1)];
      } else {
        _themeMode = ThemeMode.dark; // Default to dark
      }
      _reducedMotion = prefs.getBool(_keyReducedMotion) ?? false;
      _largeTapTargets = prefs.getBool(_keyLargeTapTargets) ?? false;
      _hapticsEnabled = prefs.getBool(_keyHaptics) ?? true;
      _accentColorIndex = prefs.getInt(_keyAccentColor) ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyTheme, mode.index);
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
  }

  Future<void> setReducedMotion(bool value) async {
    _reducedMotion = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyReducedMotion, value);
    } catch (e) {
      debugPrint('Error saving reduced motion: $e');
    }
  }

  Future<void> setLargeTapTargets(bool value) async {
    _largeTapTargets = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLargeTapTargets, value);
    } catch (e) {
      debugPrint('Error saving large tap targets: $e');
    }
  }

  Future<void> setHapticsEnabled(bool value) async {
    _hapticsEnabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyHaptics, value);
    } catch (e) {
      debugPrint('Error saving haptics: $e');
    }
  }

  Future<void> setAccentColorIndex(int index) async {
    _accentColorIndex = index;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyAccentColor, index);
    } catch (e) {
      debugPrint('Error saving accent color: $e');
    }
  }
}

