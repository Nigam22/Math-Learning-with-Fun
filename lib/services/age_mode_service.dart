import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/age_mode.dart';

/// Service for managing age and app mode preferences
class AgeModeService {
  static const String _ageInfoKey = 'age_info';
  static const String _backgroundMusicKey = 'background_music';
  static const String _soundEffectsKey = 'sound_effects';

  /// Save age information
  static Future<void> saveAgeInfo(AgeInfo ageInfo) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(ageInfo.toJson());
    await prefs.setString(_ageInfoKey, jsonString);
  }

  /// Load age information
  static Future<AgeInfo?> loadAgeInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_ageInfoKey);

    if (jsonString == null) {
      return null;
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return AgeInfo.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Determine app mode based on age
  static AppMode getModeFromAge(int age) {
    return age >= 8 ? AppMode.normalMode : AppMode.kidsMode;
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

  /// Get sound effects preference
  static Future<bool> areSoundEffectsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundEffectsKey) ?? true; // Default: enabled
  }

  /// Set sound effects preference
  static Future<void> setSoundEffectsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEffectsKey, enabled);
  }

  /// Clear age info (for switching modes)
  static Future<void> clearAgeInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ageInfoKey);
  }
}
