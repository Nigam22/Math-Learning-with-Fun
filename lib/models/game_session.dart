/// Represents a completed game session with score and stats
class GameSession {
  final String sessionId;
  final int score;
  final int totalQuestions;
  final String difficulty;
  final DateTime timestamp;
  final int correctAnswers;
  final int wrongAnswers;
  final int timeSpent; // in seconds

  GameSession({
    required this.sessionId,
    required this.score,
    required this.totalQuestions,
    required this.difficulty,
    required this.timestamp,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.timeSpent,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'score': score,
      'totalQuestions': totalQuestions,
      'difficulty': difficulty,
      'timestamp': timestamp.toIso8601String(),
      'correctAnswers': correctAnswers,
      'wrongAnswers': wrongAnswers,
      'timeSpent': timeSpent,
    };
  }

  /// Create from JSON
  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      sessionId: json['sessionId'] as String,
      score: json['score'] as int,
      totalQuestions: json['totalQuestions'] as int,
      difficulty: json['difficulty'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      correctAnswers: json['correctAnswers'] as int,
      wrongAnswers: json['wrongAnswers'] as int,
      timeSpent: json['timeSpent'] as int,
    );
  }
}

/// User progress and statistics
class UserProgress {
  int totalCoins = 0; // Earned coins
  int bestScoreEasy = 0;
  int bestScoreMedium = 0;
  int bestScoreHard = 0;
  int gamesPlayedEasy = 0;
  int gamesPlayedMedium = 0;
  int gamesPlayedHard = 0;
  bool unlockedMedium = false; // Medium unlocked if Easy score >= 50
  bool unlockedHard = false; // Hard unlocked if Medium score >= 50
  List<String> unlockedBadges = []; // Badge IDs
  String selectedCharacter = 'character_1';
  String selectedTheme = 'default';

  UserProgress();

  Map<String, dynamic> toJson() {
    return {
      'totalCoins': totalCoins,
      'bestScoreEasy': bestScoreEasy,
      'bestScoreMedium': bestScoreMedium,
      'bestScoreHard': bestScoreHard,
      'gamesPlayedEasy': gamesPlayedEasy,
      'gamesPlayedMedium': gamesPlayedMedium,
      'gamesPlayedHard': gamesPlayedHard,
      'unlockedMedium': unlockedMedium,
      'unlockedHard': unlockedHard,
      'unlockedBadges': unlockedBadges,
      'selectedCharacter': selectedCharacter,
      'selectedTheme': selectedTheme,
    };
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress()
      ..totalCoins = json['totalCoins'] as int? ?? 0
      ..bestScoreEasy = json['bestScoreEasy'] as int? ?? 0
      ..bestScoreMedium = json['bestScoreMedium'] as int? ?? 0
      ..bestScoreHard = json['bestScoreHard'] as int? ?? 0
      ..gamesPlayedEasy = json['gamesPlayedEasy'] as int? ?? 0
      ..gamesPlayedMedium = json['gamesPlayedMedium'] as int? ?? 0
      ..gamesPlayedHard = json['gamesPlayedHard'] as int? ?? 0
      ..unlockedMedium = json['unlockedMedium'] as bool? ?? false
      ..unlockedHard = json['unlockedHard'] as bool? ?? false
      ..unlockedBadges =
          List<String>.from(json['unlockedBadges'] as List? ?? [])
      ..selectedCharacter = json['selectedCharacter'] as String? ?? 'character_1'
      ..selectedTheme = json['selectedTheme'] as String? ?? 'default';
  }
}

/// Available badges/achievements
class Badge {
  final String id;
  final String title;
  final String emoji;
  final String description;

  Badge({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
  });
}

/// Predefined badges
final List<Badge> allBadges = [
  Badge(
    id: 'first_score_50',
    title: 'Quick Learner',
    emoji: '⚡',
    description: 'Score 50+ points in Easy',
  ),
  Badge(
    id: 'medium_master',
    title: 'Medium Master',
    emoji: '⭐',
    description: 'Score 70+ points in Medium',
  ),
  Badge(
    id: 'hard_legend',
    title: 'Math Legend',
    emoji: '🏆',
    description: 'Score 80+ points in Hard',
  ),
  Badge(
    id: 'perfect_score',
    title: 'Perfect!',
    emoji: '💯',
    description: 'Get 100 points in any level',
  ),
  Badge(
    id: 'consistent',
    title: 'Consistent Champ',
    emoji: '🔥',
    description: 'Play 10 games in any level',
  ),
];
