import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing user preferences (settings)
class PreferencesService {
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _backgroundMusicKey = 'background_music';
  static const String _darkModeKey = 'dark_mode';
  static const String _languageKey = 'language';
  static const String _creatorNameKey = 'creator_name';
  static const String _isAdRemovedKey = 'is_ad_removed';

  /// Get sound preference
  static Future<bool> isSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundEnabledKey) ?? true; // Default: enabled
  }

  /// Set sound preference
  static Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, enabled);
  }

  /// Get background music preference
  static Future<bool> isBackgroundMusicEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_backgroundMusicKey) ?? true; // Default: enabled
  }

  /// Set background music preference
  static Future<void> setBackgroundMusicEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_backgroundMusicKey, enabled);
  }

  /// Get dark mode preference
  static Future<bool> isDarkModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false; // Default: light mode
  }

  /// Set dark mode preference
  static Future<void> setDarkModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, enabled);
  }

  /// Get language preference
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'en'; // Default: English
  }

  /// Set language preference
  static Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
  }

  /// Get creator name (for About section)
  static Future<String> getCreatorName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_creatorNameKey) ?? 'Math Quiz Creator';
  }

  /// Set creator name
  static Future<void> setCreatorName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_creatorNameKey, name);
  }

  /// Check if ads have been removed
  static Future<bool> isAdRemoved() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isAdRemovedKey) ?? false;
  }

  /// Set ad removed status
  static Future<void> setAdRemoved(bool removed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isAdRemovedKey, removed);
  }

  /// Reset all preferences to defaults
  static Future<void> resetPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_soundEnabledKey);
    await prefs.remove(_darkModeKey);
    await prefs.remove(_languageKey);
  }
}
