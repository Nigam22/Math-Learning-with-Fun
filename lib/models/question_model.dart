import 'dart:math';

/// Represents difficulty levels for the quiz
enum Difficulty { easy, medium, hard }

/// Model class for a math question
class QuestionModel {
  final String question;
  final int correctAnswer;
  final List<int> options;

  QuestionModel({
    required this.question,
    required this.correctAnswer,
    required this.options,
  });

  /// Generates a random math question based on difficulty level
  static QuestionModel generate(Difficulty difficulty) {
    final random = Random();
    int num1, num2, answer;
    String operator;
    int maxNumber;

    // Set number range based on difficulty
    switch (difficulty) {
      case Difficulty.easy:
        maxNumber = 10;
        // Easy: only addition and subtraction
        operator = random.nextBool() ? '+' : '-';
        break;
      case Difficulty.medium:
        maxNumber = 20;
        // Medium: multiplication and division
        operator = random.nextBool() ? '×' : '÷';
        break;
      case Difficulty.hard:
        maxNumber = 50;
        // Hard: mixed operations
        final ops = ['+', '-', '×', '÷'];
        operator = ops[random.nextInt(ops.length)];
        break;
    }

    // Generate numbers and calculate answer based on operator
    switch (operator) {
      case '+':
        num1 = random.nextInt(maxNumber) + 1;
        num2 = random.nextInt(maxNumber) + 1;
        answer = num1 + num2;
        break;
      case '-':
        num1 = random.nextInt(maxNumber) + 1;
        num2 = random.nextInt(num1) + 1; // Ensure positive result
        answer = num1 - num2;
        break;
      case '×':
        num1 = random.nextInt(maxNumber ~/ 2) + 1;
        num2 = random.nextInt(10) + 1;
        answer = num1 * num2;
        break;
      case '÷':
        // Generate division that results in whole number
        num2 = random.nextInt(10) + 1;
        answer = random.nextInt(maxNumber ~/ num2) + 1;
        num1 = answer * num2;
        break;
      default:
        num1 = 1;
        num2 = 1;
        answer = 2;
    }

    // Create question string
    String question = '$num1 $operator $num2 = ?';

    // Generate wrong answer options
    Set<int> optionsSet = {answer};
    while (optionsSet.length < 4) {
      int wrongAnswer = answer + random.nextInt(20) - 10;
      if (wrongAnswer > 0) {
        optionsSet.add(wrongAnswer);
      }
    }

    // Shuffle options
    List<int> options = optionsSet.toList()..shuffle();

    return QuestionModel(
      question: question,
      correctAnswer: answer,
      options: options,
    );
  }
}
