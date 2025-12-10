import 'package:flutter/material.dart';
import 'dart:math';

/// Represents a theme with background colors and styling
class AppTheme {
  final String id;
  final String name;
  final List<Color> gradientColors;
  final Color accentColor;

  AppTheme({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.accentColor,
  });
}

/// Service for managing themes and dynamic backgrounds
class ThemeService {
  static final List<AppTheme> availableThemes = [
    AppTheme(
      id: 'default',
      name: 'Rainbow',
      gradientColors: [
        Colors.purple.shade300,
        Colors.blue.shade400,
        Colors.pink.shade300,
      ],
      accentColor: Colors.purple,
    ),
    AppTheme(
      id: 'morning',
      name: 'Sunny Morning',
      gradientColors: [
        Colors.orange.shade300,
        Colors.yellow.shade300,
        Colors.red.shade200,
      ],
      accentColor: Colors.orange,
    ),
    AppTheme(
      id: 'ocean',
      name: 'Ocean Blue',
      gradientColors: [
        Colors.blue.shade300,
        Colors.cyan.shade300,
        Colors.teal.shade300,
      ],
      accentColor: Colors.cyan,
    ),
    AppTheme(
      id: 'forest',
      name: 'Forest Green',
      gradientColors: [
        Colors.green.shade300,
        Colors.greenAccent.shade400,
        Colors.lime.shade300,
      ],
      accentColor: Colors.green,
    ),
    AppTheme(
      id: 'sunset',
      name: 'Sunset',
      gradientColors: [
        Colors.orange.shade400,
        Colors.red.shade400,
        Colors.purple.shade400,
      ],
      accentColor: Colors.deepOrange,
    ),
    AppTheme(
      id: 'space',
      name: 'Space',
      gradientColors: [
        Colors.indigo.shade400,
        Colors.purple.shade400,
        Colors.blue.shade500,
      ],
      accentColor: Colors.indigo,
    ),
  ];

  /// Get theme by ID
  static AppTheme getThemeById(String id) {
    try {
      return availableThemes.firstWhere((theme) => theme.id == id);
    } catch (e) {
      return availableThemes[0]; // Return default theme
    }
  }

  /// Get random theme
  static AppTheme getRandomTheme() {
    return availableThemes[Random().nextInt(availableThemes.length)];
  }

  /// Get theme by difficulty
  static AppTheme getThemeByDifficulty(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return getThemeById('morning');
      case 'medium':
        return getThemeById('ocean');
      case 'hard':
        return getThemeById('space');
      default:
        return getThemeById('default');
    }
  }
}
