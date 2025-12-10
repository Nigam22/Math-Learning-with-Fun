import 'dart:math';
import '../models/age_mode.dart';

/// Service for generating kids mode questions with visual representation
class KidsModeQuestionService {
  static const List<String> toyEmojis = ['🧸', '🪀', '🎮', '🎯'];
  static const List<String> fruitEmojis = ['🍎', '🍊', '🍌', '🍓'];
  static const List<String> balloonEmojis = ['🎈', '🎉', '⭐', '🌟'];
  static const List<String> candyEmojis = ['🍭', '🍬', '🧁', '🍪'];
  static const List<String> animalEmojis = ['🐶', '🐱', '🐭', '🐹'];

  static final Random _random = Random();

  /// Generate a random kids mode question
  static KidsModeQuestion generateQuestion() {
    final questionType = _random.nextInt(4);
    
    switch (questionType) {
      case 0:
        return _generateAdditionQuestion();
      case 1:
        return _generateSubtractionQuestion();
      case 2:
        return _generateCountingQuestion();
      default:
        return _generateMatchingQuestion();
    }
  }

  /// Generate addition question (1-5)
  static KidsModeQuestion _generateAdditionQuestion() {
    final num1 = _random.nextInt(3) + 1; // 1-3
    final num2 = _random.nextInt(3) + 1; // 1-3
    final answer = num1 + num2;

    final emoji = balloonEmojis[_random.nextInt(balloonEmojis.length)];
    final emojiLine1 = emoji * num1;
    final emojiLine2 = emoji * num2;

    return KidsModeQuestion(
      question: '$emojiLine1\n+\n$emojiLine2',
      correctAnswer: answer,
      options: _generateOptions(answer, maxValue: 6),
      emoji: emoji,
      voicePrompt: 'How many ${emoji}s are there in total?',
    );
  }

  /// Generate subtraction question (1-5)
  static KidsModeQuestion _generateSubtractionQuestion() {
    final num1 = _random.nextInt(3) + 2; // 2-4
    final num2 = _random.nextInt(num1); // Less than num1
    final answer = num1 - num2;

    final emoji = fruitEmojis[_random.nextInt(fruitEmojis.length)];
    final emojiLine1 = emoji * num1;
    final emojiLine2 = emoji * num2;

    return KidsModeQuestion(
      question: '$emojiLine1\n-\n$emojiLine2',
      correctAnswer: answer,
      options: _generateOptions(answer, maxValue: 5),
      emoji: emoji,
      voicePrompt: 'Remove some ${emoji}s. How many are left?',
    );
  }

  /// Generate simple counting question
  static KidsModeQuestion _generateCountingQuestion() {
    final count = _random.nextInt(4) + 1; // 1-4
    final emoji = toyEmojis[_random.nextInt(toyEmojis.length)];
    final emojiLine = emoji * count;

    return KidsModeQuestion(
      question: '$emojiLine\n\n= ?',
      correctAnswer: count,
      options: _generateOptions(count, maxValue: 5),
      emoji: emoji,
      voicePrompt: 'Count the ${emoji}s. How many do you see?',
    );
  }

  /// Generate matching question
  static KidsModeQuestion _generateMatchingQuestion() {
    final num1 = _random.nextInt(3) + 1;
    final num2 = _random.nextInt(3) + 1;
    final answer = num1 + num2;

    final emoji1 = toyEmojis[_random.nextInt(toyEmojis.length)];
    final emoji2 = fruitEmojis[_random.nextInt(fruitEmojis.length)];
    final emojiLine1 = emoji1 * num1;
    final emojiLine2 = emoji2 * num2;

    return KidsModeQuestion(
      question: '$emojiLine1 and $emojiLine2\n\nHow many in total?',
      correctAnswer: answer,
      options: _generateOptions(answer, maxValue: 6),
      emoji: '$emoji1 $emoji2',
      voicePrompt: 'Count all the toys and fruits. How many altogether?',
    );
  }

  /// Generate answer options
  static List<int> _generateOptions(int correctAnswer, {required int maxValue}) {
    final options = <int>{correctAnswer};

    while (options.length < 4) {
      final wrong = _random.nextInt(maxValue) + 1;
      if (wrong != correctAnswer && !options.contains(wrong)) {
        options.add(wrong);
      }
    }

    return options.toList()..shuffle();
  }
}

/// Extension to repeat emoji
extension StringRepeat on String {
  String operator *(int times) {
    return List.filled(times, this).join();
  }
}
