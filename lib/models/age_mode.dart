/// Enum for app modes based on age
enum AppMode { kidsMode, normalMode }

/// Class to store age information
class AgeInfo {
  final int age;
  final AppMode mode;
  final DateTime selectedAt;

  AgeInfo({
    required this.age,
    required this.mode,
    required this.selectedAt,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'mode': mode.toString().split('.').last,
      'selectedAt': selectedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory AgeInfo.fromJson(Map<String, dynamic> json) {
    final modeString = json['mode'] as String;
    final mode = modeString == 'kidsMode' ? AppMode.kidsMode : AppMode.normalMode;
    
    return AgeInfo(
      age: json['age'] as int,
      mode: mode,
      selectedAt: DateTime.parse(json['selectedAt'] as String),
    );
  }
}

/// Kids mode questions with visual representation
class KidsModeQuestion {
  final String question; // Visual description
  final int correctAnswer;
  final List<int> options;
  final String emoji; // Emoji representation
  final String voicePrompt; // Voice narration text

  KidsModeQuestion({
    required this.question,
    required this.correctAnswer,
    required this.options,
    required this.emoji,
    required this.voicePrompt,
  });
}

/// Draggable item for kids mode
class DraggableItem {
  final int value;
  final String emoji;
  final String label;

  DraggableItem({
    required this.value,
    required this.emoji,
    required this.label,
  });
}
