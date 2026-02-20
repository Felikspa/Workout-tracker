import 'package:flutter/material.dart';
import '../../data/database/database_helper.dart';

// Settings keys
class SettingsKeys {
  static const String language = 'language';
  static const String themeMode = 'themeMode';
}

class SettingsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  
  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.dark;
  bool _isInitialized = false;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isInitialized => _isInitialized;

  // Check if current locale is English
  bool get isEnglish => _locale.languageCode == 'en';

  Future<void> init() async {
    if (_isInitialized) return;
    
    // Load saved settings
    final savedLanguage = await _db.getSetting(SettingsKeys.language);
    final savedTheme = await _db.getSetting(SettingsKeys.themeMode);

    if (savedLanguage != null) {
      _locale = Locale(savedLanguage);
    }

    if (savedTheme != null) {
      _themeMode = savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark;
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    
    _locale = locale;
    await _db.setSetting(SettingsKeys.language, locale.languageCode);
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final newLocale = _locale.languageCode == 'en' 
        ? const Locale('zh') 
        : const Locale('en');
    await setLocale(newLocale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    await _db.setSetting(SettingsKeys.themeMode, mode == ThemeMode.light ? 'light' : 'dark');
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final newMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newMode);
  }
}
