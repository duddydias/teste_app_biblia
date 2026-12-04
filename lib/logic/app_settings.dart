import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs);

  static const _kDarkMode = 'settings_dark_mode';
  static const _kSoundEnabled = 'settings_sound_enabled';
  static const _kLanguage = 'settings_language';

  final SharedPreferences _prefs;

  static Future<AppSettings> create() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings._(prefs);
  }

  /// Inicia em modo escuro por padrão.
  bool get isDarkMode => _prefs.getBool(_kDarkMode) ?? true;

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  bool get soundEnabled => _prefs.getBool(_kSoundEnabled) ?? true;

  String get languageCode => _prefs.getString(_kLanguage) ?? 'pt_BR';

  Future<void> toggleTheme() async {
    await _prefs.setBool(_kDarkMode, !isDarkMode);
    notifyListeners();
  }

  Future<void> toggleSound() async {
    await _prefs.setBool(_kSoundEnabled, !soundEnabled);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    await _prefs.setString(_kLanguage, code);
    notifyListeners();
  }
}