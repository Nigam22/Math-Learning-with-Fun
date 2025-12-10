import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing app mode selection and persistence
class ModeService {
  static const String _selectedModeKey = 'selected_mode';
  
  // Mode constants
  static const String MODE_KIDS = 'kids';
  static const String MODE_NORMAL = 'normal';

  /// Get the currently selected mode
  static Future<String?> getSelectedMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedModeKey);
  }

  /// Save the selected mode
  static Future<void> setSelectedMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedModeKey, mode);
  }

  /// Clear the selected mode (for resetting)
  static Future<void> clearSelectedMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedModeKey);
  }

  /// Check if user has selected a mode before
  static Future<bool> hasModeSelected() async {
    final mode = await getSelectedMode();
    return mode != null;
  }
}
