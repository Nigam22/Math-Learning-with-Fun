import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import '../models/age_mode.dart';
import '../services/kids_mode_service.dart';
import '../services/sound_service.dart';
import '../services/ads_service.dart';
import '../services/preferences_service.dart';
import 'mode_selection_screen.dart';

/// Kids mode screen with visual, interactive learning (ages 3-7)
class KidsModeScreen extends StatefulWidget {
  const KidsModeScreen({Key? key}) : super(key: key);

  @override
  State<KidsModeScreen> createState() => _KidsModeScreenState();
}

class _KidsModeScreenState extends State<KidsModeScreen>
    with SingleTickerProviderStateMixin {
  // Game state
  late KidsModeQuestion currentQuestion;
  int score = 0;
  int questionCount = 0;
  final int totalQuestions = 5;
  int timeRemaining = 10;
  Timer? _timer;
  int? selectedAnswer;
  bool isAnswered = false;
  late AnimationController _celebrationController;
  late ConfettiController _confettiController;
  final soundService = SoundService();
  bool _isAdRemoved = false;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    // Start background music if enabled
    soundService.startBackgroundMusic();
    _loadAdRemovalStatus();
    _generateNewQuestion();
  }

  /// Load ad removal status
  Future<void> _loadAdRemovalStatus() async {
    final isRemoved = await PreferencesService.isAdRemoved();
    setState(() {
      _isAdRemoved = isRemoved;
    });
    // Load banner ad for kids mode (non-personalized)
    if (!isRemoved) {
      await AdsService.loadBannerAd(nonPersonalized: true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _celebrationController.dispose();
    _confettiController.dispose();
    // Don't stop background music - let it continue playing
    // soundService.stopBackgroundMusic();
    // Don't dispose the singleton sound service
    // soundService.dispose();
    super.dispose();
  }

  /// Generate a new question
  void _generateNewQuestion() {
    setState(() {
      currentQuestion = KidsModeQuestionService.generateQuestion();
      selectedAnswer = null;
      isAnswered = false;
      timeRemaining = 10;
      questionCount++;
    });
    _startTimer();
  }

  /// Start countdown timer
  void _startTimer() {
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

  /// Handle answer selection
  void _handleAnswer(int? answer) {
    if (isAnswered) return;

    setState(() {
      isAnswered = true;
      selectedAnswer = answer;
      _timer?.cancel();

      // Check if correct
      if (answer == currentQuestion.correctAnswer) {
        score++;
        soundService.playCorrectSound();
        _playCorrectAnimation();
      } else if (answer != null) {
        soundService.playWrongSound();
      }
    });

    // Move to next question or finish
    Future.delayed(const Duration(seconds: 2), () {
      if (questionCount >= totalQuestions) {
        _showFinishScreen();
      } else {
        _generateNewQuestion();
      }
    });
  }

  /// Play correct answer animation
  void _playCorrectAnimation() {
    _celebrationController.forward().then((_) {
      _celebrationController.reverse();
    });
    _confettiController.play();
  }

  /// Show finish screen with celebration
  void _showFinishScreen() {
    soundService.playCompleteSound();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Stack(
        children: [
          // Main dialog
          Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade300, Colors.blue.shade300],
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  // Celebration emoji
                  const Text(
                    '🎉🎊🎈',
                    style: TextStyle(fontSize: 60),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    'Amazing! 🌟',
                    style: GoogleFonts.bubblegumSans(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade700,
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Score display
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade400,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'You got $score out of $totalQuestions! ⭐',
                      style: GoogleFonts.bubblegumSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Message
                  Text(
                    _getMotivationalMessage(),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),
                  // Buttons
                  Column(
                    children: [
                      // Play New Quiz button (Blue)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {
                              score = 0;
                              questionCount = 0;
                              _generateNewQuestion();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade500,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 8,
                          ),
                          child: Text(
                            'Play New Quiz 🎮',
                            style: GoogleFonts.bubblegumSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Play Again button (Orange)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {
                              score = 0;
                              questionCount = 0;
                              _generateNewQuestion();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade500,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 8,
                          ),
                          child: Text(
                            'Play Again 🔄',
                            style: GoogleFonts.bubblegumSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Home button (Purple)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ModeSelectionScreen(
                                  showContinueOption: true,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade500,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 8,
                          ),
                          child: Text(
                            'Home 🏠',
                            style: GoogleFonts.bubblegumSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ],
                ),
              ),
            ),
          ),
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.yellow,
                Colors.pink,
                Colors.orange,
              ],
              numberOfParticles: 50,
              gravity: 0.3,
            ),
          ),
        ],
      ),
    );
    _confettiController.play();
  }

  /// Get motivational message based on score
  String _getMotivationalMessage() {
    if (score == totalQuestions) {
      return 'Perfect! You are a math genius! 🌟🌟🌟';
    } else if (score >= 4) {
      return 'Awesome! You are super smart! 🚀';
    } else if (score >= 2) {
      return 'Good job! You are doing great! 💪';
    } else {
      return 'Keep practicing! You\'ll get better! 📚';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Cartoon background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.cyan.shade200, // Sky
                  Colors.cyan.shade100,
                  Colors.green.shade300, // Grass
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Top bar with score, timer, and back button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Back button
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const ModeSelectionScreen(
                                          showContinueOption: true,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: const Text(
                                      '← Back',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple,
                                      ),
                                    ),
                                  ),
                                ),
                                // Score
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '⭐ $score/$totalQuestions',
                                        style: GoogleFonts.bubblegumSans(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Timer
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: timeRemaining <= 3
                                        ? Colors.red
                                        : Colors.orange,
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '⏰ $timeRemaining',
                                      style: GoogleFonts.bubblegumSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Question progress
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Question $questionCount of $totalQuestions',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: questionCount / totalQuestions,
                                backgroundColor: Colors.white.withOpacity(0.3),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.amber),
                                minHeight: 12,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Chalkboard with question
                            _buildChalkboard(),
                            const SizedBox(height: 20),
                            // Answer options
                            _buildAnswerOptions(),
                            const SizedBox(height: 20),
                            // Banner Ad (only if not removed)
                            if (!_isAdRemoved)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: AdsService.getBannerAdWidget(useShared: false),
                              ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Confetti overlay during game
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.yellow,
                Colors.pink,
                Colors.orange,
              ],
              numberOfParticles: 30,
              gravity: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Build chalkboard-style question display
  Widget _buildChalkboard() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(
          parent: _celebrationController,
          curve: Curves.elasticOut,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width - 32,
        ),
        decoration: BoxDecoration(
          color: Colors.green.shade600,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: Colors.brown.shade400,
            width: 8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Question text (visual) with auto-scaling
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                currentQuestion.question,
                style: GoogleFonts.bubblegumSans(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
              ),
            ),
            const SizedBox(height: 20),
            // Answer input area
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
              ),
              child: selectedAnswer != null
                  ? Center(
                      child: Text(
                        isAnswered &&
                                selectedAnswer ==
                                    currentQuestion.correctAnswer
                            ? '✅'
                            : '❌',
                        style: const TextStyle(fontSize: 60),
                      ),
                    )
                  : const Center(
                      child: Text(
                        '?',
                        style: TextStyle(
                          fontSize: 60,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build draggable answer options
  Widget _buildAnswerOptions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        currentQuestion.options.length,
        (index) {
          final option = currentQuestion.options[index];
          final isCorrect = option == currentQuestion.correctAnswer;
          final isSelected = option == selectedAnswer;

          return _buildAnswerButton(option, isCorrect, isSelected);
        },
      ),
    );
  }

  /// Build individual answer button
  Widget _buildAnswerButton(int option, bool isCorrect, bool isSelected) {
    Color buttonColor = Colors.blue.shade400;
    if (isAnswered && isSelected) {
      buttonColor = isCorrect ? Colors.green : Colors.red;
    } else if (isAnswered && isCorrect) {
      buttonColor = Colors.green;
    }

    return GestureDetector(
      onTap: isAnswered ? null : () => _handleAnswer(option),
      onTapDown: (details) {
        // Suppress the global tap sound for option taps to avoid overlap
  SoundService().suppressTapFor(const Duration(milliseconds: 500));
      },
      child: Container(
        width: 75,
        height: 75,
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            option.toString(),
            style: GoogleFonts.bubblegumSans(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
