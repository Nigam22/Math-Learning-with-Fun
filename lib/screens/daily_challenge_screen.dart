import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/question_model.dart';
import '../models/game_session.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';
import 'result_screen.dart';

/// Daily challenge screen with 5 tricky random questions
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({Key? key}) : super(key: key);

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  late UserProgress userProgress;
  bool isLoading = true;
  bool alreadyPlayed = false;

  @override
  void initState() {
    super.initState();
    _checkDailyStatus();
  }

  /// Check if user has already played today
  Future<void> _checkDailyStatus() async {
    final progress = await StorageService.loadUserProgress();
    final sessions = await StorageService.loadGameSessions();

    final today = DateTime.now();
    final playedToday = sessions.any((session) {
      final same = session.timestamp.year == today.year &&
          session.timestamp.month == today.month &&
          session.timestamp.day == today.day;
      return same;
    });

    setState(() {
      userProgress = progress;
      alreadyPlayed = playedToday;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.purple.shade300, Colors.blue.shade400],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade300,
              Colors.yellow.shade300,
              Colors.pink.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daily Challenge 🎯',
                        style: GoogleFonts.bubblegumSans(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // Challenge info card
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '⭐ Special Challenge ⭐',
                          style: GoogleFonts.bubblegumSans(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'Answer 5 tricky questions!',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: Colors.grey.shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              _buildRewardItem(
                                '💰',
                                '50 Coins',
                                'Complete the challenge',
                              ),
                              const SizedBox(height: 10),
                              _buildRewardItem(
                                '🏆',
                                'Badge Unlock',
                                'High score (80+)',
                              ),
                              const SizedBox(height: 10),
                              _buildRewardItem(
                                '⚡',
                                'Daily Streak',
                                'Play tomorrow too!',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Status message
                        if (alreadyPlayed)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.amber,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.amber,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'You already played today! Come back tomorrow!',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.amber.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ElevatedButton(
                            onPressed: () {
                              // Launch daily challenge (5 questions with mixed difficulty)
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DailyChallengeGameScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.purple.shade700,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 50,
                                vertical: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.play_arrow, size: 28),
                                const SizedBox(width: 10),
                                Text(
                                  'Start Challenge!',
                                  style: GoogleFonts.bubblegumSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Helper to build reward item
  Widget _buildRewardItem(String emoji, String title, String description) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.purple.shade700,
              ),
            ),
            Text(
              description,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Daily challenge game screen (5 questions)
class DailyChallengeGameScreen extends StatefulWidget {
  const DailyChallengeGameScreen({Key? key}) : super(key: key);

  @override
  State<DailyChallengeGameScreen> createState() =>
      _DailyChallengeGameScreenState();
}

class _DailyChallengeGameScreenState extends State<DailyChallengeGameScreen>
    with SingleTickerProviderStateMixin {
  // Game state variables (5 questions instead of 10)
  int currentQuestionIndex = 0;
  int score = 0;
  int correctAnswers = 0;
  int wrongAnswers = 0;
  int startTime = 0;
  final int totalQuestions = 5;
  final int timePerQuestion = 10; // Shorter time for more difficulty
  int timeRemaining = 10;
  Timer? _timer;
  late List<QuestionModel> questions;
  int? selectedAnswer;
  bool isAnswered = false;
  late AnimationController _buttonAnimationController;
  final soundService = SoundService();

  @override
  void initState() {
    super.initState();
    startTime = DateTime.now().millisecondsSinceEpoch;
    // Start background music
    soundService.startBackgroundMusic();
    // Generate mixed difficulty questions
    questions = List.generate(
      totalQuestions,
      (index) {
        // Mix all difficulties for daily challenge
        final difficulties = [
          Difficulty.easy,
          Difficulty.medium,
          Difficulty.hard
        ];
        final difficulty = difficulties[index % 3];
        return QuestionModel.generate(difficulty);
      },
    );
    _startTimer();
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _buttonAnimationController.dispose();
    // Don't stop background music - let it continue playing
    // soundService.stopBackgroundMusic();
    super.dispose();
  }

  void _startTimer() {
    timeRemaining = timePerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (timeRemaining > 0) {
          timeRemaining--;
        } else {
          _handleAnswer(null);
        }
      });
    });
  }

  void _handleAnswer(int? answer) {
    if (isAnswered) return;

    setState(() {
      isAnswered = true;
      selectedAnswer = answer;
      _timer?.cancel();

      if (answer == questions[currentQuestionIndex].correctAnswer) {
        score += 10;
        correctAnswers++;
        // Play correct sound
        SoundService().playCorrectSound();
      } else {
        score -= 5;
        wrongAnswers++;
        if (score < 0) score = 0;
        // Play wrong sound
        SoundService().playWrongSound();
      }
    });

    _buttonAnimationController.forward().then((_) {
      _buttonAnimationController.reverse();
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (currentQuestionIndex < totalQuestions - 1) {
        setState(() {
          currentQuestionIndex++;
          isAnswered = false;
          selectedAnswer = null;
        });
        _startTimer();
      } else {
        final timeSpent =
            (DateTime.now().millisecondsSinceEpoch - startTime) ~/ 1000;
        // Play complete sound
        SoundService().playCompleteSound();
        _timer?.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              score: score,
              totalQuestions: totalQuestions,
              difficulty: Difficulty.hard, // Mark as hard challenge
              correctAnswers: correctAnswers,
              wrongAnswers: wrongAnswers,
              timeSpent: timeSpent,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade300,
              Colors.pink.shade400,
              Colors.purple.shade400,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          // Top bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'Score: $score',
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple.shade700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: timeRemaining <= 3
                                      ? Colors.red
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '$timeRemaining s',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: timeRemaining <= 3
                                          ? Colors.white
                                          : Colors.purple.shade700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Progress
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Daily Challenge - Question ${currentQuestionIndex + 1}/$totalQuestions',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (currentQuestionIndex + 1) / totalQuestions,
                              backgroundColor: Colors.white.withOpacity(0.3),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(Colors.amber),
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Question
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 25,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                currentQuestion.question,
                                style: GoogleFonts.bubblegumSans(
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple.shade700,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Answer buttons
                          Expanded(
                            child: GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 1.5,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 15,
                              ),
                              itemCount: currentQuestion.options.length,
                              itemBuilder: (context, index) {
                                final option = currentQuestion.options[index];
                                final isCorrect =
                                    option == currentQuestion.correctAnswer;
                                final isSelected = option == selectedAnswer;

                                Color buttonColor;
                                if (isAnswered) {
                                  if (isCorrect) {
                                    buttonColor = Colors.green;
                                  } else if (isSelected) {
                                    buttonColor = Colors.red;
                                  } else {
                                    buttonColor = Colors.grey;
                                  }
                                } else {
                                  buttonColor = Colors.white;
                                }

                                return ScaleTransition(
                                  scale: Tween<double>(begin: 1.0, end: 0.95).animate(
                                    CurvedAnimation(
                                      parent: _buttonAnimationController,
                                      curve: Curves.easeInOut,
                                    ),
                                  ),
                                  child: Material(
                                    color: buttonColor,
                                    borderRadius: BorderRadius.circular(20),
                                    elevation: 5,
                                    child: InkWell(
                                      onTap: isAnswered
                                          ? null
                                          : () => _handleAnswer(option),
                                      onTapDown: (details) {
                                        // Suppress the global tap sound for option taps to avoid overlap
                                        SoundService().suppressTapFor(const Duration(milliseconds: 500));
                                      },
                                      borderRadius: BorderRadius.circular(20),
                                      child: Center(
                                        child: Text(
                                          option.toString(),
                                          style: GoogleFonts.bubblegumSans(
                                            fontSize: 36,
                                            fontWeight: FontWeight.bold,
                                            color: buttonColor == Colors.white
                                                ? Colors.purple.shade700
                                                : Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
