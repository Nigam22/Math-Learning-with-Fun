import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_session.dart';

/// Service for managing local data storage using SharedPreferences
class StorageService {
  static const String _userProgressKey = 'user_progress';
  static const String _gameSessionsKey = 'game_sessions';

  /// Save user progress to local storage
  static Future<void> saveUserProgress(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(progress.toJson());
    await prefs.setString(_userProgressKey, jsonString);
  }

  /// Load user progress from local storage
  static Future<UserProgress> loadUserProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userProgressKey);

    if (jsonString == null) {
      return UserProgress();
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserProgress.fromJson(json);
    } catch (e) {
      return UserProgress();
    }
  }

  /// Save a game session
  static Future<void> saveGameSession(GameSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final sessions = await loadGameSessions();
    sessions.add(session);

    final jsonList = sessions.map((s) => s.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await prefs.setString(_gameSessionsKey, jsonString);
  }

  /// Load all game sessions
  static Future<List<GameSession>> loadGameSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_gameSessionsKey);

    if (jsonString == null) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((item) => GameSession.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get best scores for all difficulties
  static Future<Map<String, int>> getBestScores() async {
    final progress = await loadUserProgress();
    return {
      'easy': progress.bestScoreEasy,
      'medium': progress.bestScoreMedium,
      'hard': progress.bestScoreHard,
    };
  }

  /// Update best score for a difficulty
  static Future<void> updateBestScore(String difficulty, int newScore) async {
    final progress = await loadUserProgress();

    switch (difficulty.toLowerCase()) {
      case 'easy':
        if (newScore > progress.bestScoreEasy) {
          progress.bestScoreEasy = newScore;
        }
        progress.gamesPlayedEasy++;
        break;
      case 'medium':
        if (newScore > progress.bestScoreMedium) {
          progress.bestScoreMedium = newScore;
        }
        progress.gamesPlayedMedium++;
        // Unlock hard if score >= 50
        if (progress.bestScoreMedium >= 50) {
          progress.unlockedHard = true;
        }
        break;
      case 'hard':
        if (newScore > progress.bestScoreHard) {
          progress.bestScoreHard = newScore;
        }
        progress.gamesPlayedHard++;
        break;
    }

    // Unlock medium if Easy score >= 50
    if (progress.bestScoreEasy >= 50) {
      progress.unlockedMedium = true;
    }

    await saveUserProgress(progress);
  }

  /// Add coins to user progress
  static Future<void> addCoins(int amount) async {
    final progress = await loadUserProgress();
    progress.totalCoins += amount;
    await saveUserProgress(progress);
  }

  /// Unlock a badge
  static Future<void> unlockBadge(String badgeId) async {
    final progress = await loadUserProgress();
    if (!progress.unlockedBadges.contains(badgeId)) {
      progress.unlockedBadges.add(badgeId);
      await saveUserProgress(progress);
    }
  }

  /// Check and unlock badges based on score
  static Future<void> checkAndUnlockBadges(
      String difficulty, int score) async {
    final progress = await loadUserProgress();

    switch (difficulty.toLowerCase()) {
      case 'easy':
        if (score >= 50 && !progress.unlockedBadges.contains('first_score_50')) {
          await unlockBadge('first_score_50');
        }
        if (score == 100 &&
            !progress.unlockedBadges.contains('perfect_score')) {
          await unlockBadge('perfect_score');
        }
        if (progress.gamesPlayedEasy >= 10 &&
            !progress.unlockedBadges.contains('consistent')) {
          await unlockBadge('consistent');
        }
        break;
      case 'medium':
        if (score >= 70 && !progress.unlockedBadges.contains('medium_master')) {
          await unlockBadge('medium_master');
        }
        if (score == 100 &&
            !progress.unlockedBadges.contains('perfect_score')) {
          await unlockBadge('perfect_score');
        }
        break;
      case 'hard':
        if (score >= 80 && !progress.unlockedBadges.contains('hard_legend')) {
          await unlockBadge('hard_legend');
        }
        if (score == 100 &&
            !progress.unlockedBadges.contains('perfect_score')) {
          await unlockBadge('perfect_score');
        }
        break;
    }
  }

  /// Clear all data (useful for debugging)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userProgressKey);
    await prefs.remove(_gameSessionsKey);
  }

  /// Reset progress (clear scores and coins)
  static Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userProgressKey);
    // Sessions remain for history
  }
}
