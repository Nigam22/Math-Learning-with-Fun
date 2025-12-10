import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/question_model.dart';
import '../services/ads_service.dart';
import '../services/preferences_service.dart';
import '../services/sound_service.dart';
import 'result_screen.dart';

/// Main quiz screen that displays questions and handles game logic
class QuizScreen extends StatefulWidget {
  final Difficulty difficulty;
  // Optional list of questions to reuse (used for "Play Again")
  final List<QuestionModel>? initialQuestions;

  const QuizScreen({Key? key, required this.difficulty, this.initialQuestions}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  // Game state variables
  int currentQuestionIndex = 0;
  int score = 0;
  int correctAnswers = 0;
  int wrongAnswers = 0;
  int startTime = 0;
  late int totalQuestions;
  final int timePerQuestion = 15; // seconds
  int timeRemaining = 15;
  Timer? _timer;
  late List<QuestionModel> questions;
  int? selectedAnswer;
  bool isAnswered = false;
  late AnimationController _buttonAnimationController;
  bool _isAdRemoved = false;
  final soundService = SoundService();

  @override
  void initState() {
    super.initState();
    startTime = DateTime.now().millisecondsSinceEpoch;
    // Start background music
    soundService.startBackgroundMusic();
    // Use provided questions if available (for "Play Again"), otherwise generate
    questions = widget.initialQuestions ?? List.generate(
      10,
      (index) => QuestionModel.generate(widget.difficulty),
    );
    totalQuestions = questions.length;
    // Start timer for first question
    _startTimer();
    // Initialize button animation controller
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _loadAdRemovalStatus();
  }

  /// Load ad removal status and load banner ad
  Future<void> _loadAdRemovalStatus() async {
    final isRemoved = await PreferencesService.isAdRemoved();
    setState(() {
      _isAdRemoved = isRemoved;
    });
    // Load banner ad for normal mode (personalized ads allowed)
    if (!isRemoved) {
      await AdsService.loadBannerAd(nonPersonalized: false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _buttonAnimationController.dispose();
    // Don't stop background music - let it continue playing
    // soundService.stopBackgroundMusic();
    super.dispose();
  }

  /// Starts countdown timer for current question
  void _startTimer() {
    timeRemaining = timePerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (timeRemaining > 0) {
          timeRemaining--;
        } else {
          // Time's up - treat as wrong answer
          _handleAnswer(null);
        }
      });
    });
  }

  /// Show confirmation dialog before quitting quiz
  Future<bool?> _showQuitConfirmation(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Quit Quiz?',
          style: GoogleFonts.bubblegumSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        content: Text(
          'Are you sure you want to quit this quiz? Your progress will not be saved.',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.grey.shade700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'continue',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Quite',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ) ?? false;
  }

  /// Handles answer selection and scoring
  void _handleAnswer(int? answer) {
    if (isAnswered) return;

    // Prevent the global tap sound from playing for this interaction so the
    // correct/wrong sound can be heard cleanly.
    soundService.suppressTapFor(const Duration(milliseconds: 500));

    setState(() {
      isAnswered = true;
      selectedAnswer = answer;
      _timer?.cancel();

      // Check if answer is correct
      if (answer == questions[currentQuestionIndex].correctAnswer) {
        score += 10; // +10 points for correct answer
        correctAnswers++;
        // Play correct sound
        soundService.playCorrectSound();
      } else {
        score -= 5; // -5 points for wrong answer
        wrongAnswers++;
        if (score < 0) score = 0; // Don't allow negative scores
        // Play wrong sound
        soundService.playWrongSound();
      }
    });

    // Trigger button animation
    _buttonAnimationController.forward().then((_) {
      _buttonAnimationController.reverse();
    });

    // Move to next question or show results after delay
    Future.delayed(const Duration(seconds: 2), () async {
      if (currentQuestionIndex < totalQuestions - 1) {
        setState(() {
          currentQuestionIndex++;
          isAnswered = false;
          selectedAnswer = null;
        });
        _startTimer();
      } else {
        // Quiz finished - calculate time spent
        final timeSpent =
            (DateTime.now().millisecondsSinceEpoch - startTime) ~/ 1000;
        // Stop timer
        _timer?.cancel();
        // Play complete sound (service delays playback by 2s internally)
        try {
          await soundService.playCompleteSound();
        } catch (e) {
          print('Error playing complete sound: $e');
        }
        // Navigate to result screen with all stats
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              score: score,
              totalQuestions: totalQuestions,
              difficulty: widget.difficulty,
              correctAnswers: correctAnswers,
              wrongAnswers: wrongAnswers,
              timeSpent: timeSpent,
              previousQuestions: questions,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];

    return WillPopScope(
      onWillPop: () async {
        // Show quit confirmation
        return await _showQuitConfirmation(context) ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () {
              Navigator.pop(context, true);
            }
            
          ),
          title: Text(
            'Question ${currentQuestionIndex + 1}/$totalQuestions',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Container(
          // Gradient background
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.blue.shade300,
                Colors.purple.shade400,
                Colors.pink.shade300,
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Use a sized box matching available height so children (Expanded/GridView)
                // receive bounded constraints. Avoid putting Expanded inside an
                // unbounded SingleChildScrollView which causes "RenderBox was not laid out".
                return SizedBox(
                  height: constraints.maxHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        // Top bar with score and timer
                        _buildTopBar(),
                        const SizedBox(height: 20),
                        // Progress indicator
                        _buildProgressBar(),
                        const SizedBox(height: 20),
                        // Question card
                        _buildQuestionCard(currentQuestion),
                        const SizedBox(height: 20),
                        // Answer options (takes remaining space)
                        Expanded(
                          child: _buildAnswerOptions(currentQuestion),
                        ),
                        const SizedBox(height: 20),
                        // Banner Ad (only if not removed)
                            if (!_isAdRemoved)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                // Use per-screen banner so ad can stay visible while
                                // the user interacts with the quiz.
                                child: AdsService.getBannerAdWidget(useShared: false),
                              ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the top bar with score and timer
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Score display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              Text(
                'Score: $score',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
            ],
          ),
        ),
        // Timer display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: timeRemaining <= 5 ? Colors.red : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.timer,
                color: timeRemaining <= 5 ? Colors.white : Colors.blue.shade700,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                '$timeRemaining s',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color:
                      timeRemaining <= 5 ? Colors.white : Colors.blue.shade700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the progress bar showing question number
  Widget _buildProgressBar() {
    return Column(
      children: [
        Text(
          'Question ${currentQuestionIndex + 1} of $totalQuestions',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (currentQuestionIndex + 1) / totalQuestions,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
            minHeight: 10,
          ),
        ),
      ],
    );
  }

  /// Builds the question card
  Widget _buildQuestionCard(QuestionModel question) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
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
          question.question,
          style: GoogleFonts.bubblegumSans(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.purple.shade700,
          ),
          textAlign: TextAlign.center,
          maxLines: 3,
        ),
      ),
    );
  }

  /// Builds the answer option buttons
  Widget _buildAnswerOptions(QuestionModel question) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: question.options.length,
      itemBuilder: (context, index) {
        final option = question.options[index];
        final isCorrect = option == question.correctAnswer;
        final isSelected = option == selectedAnswer;

        // Determine button color based on answer state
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

        return _buildAnswerButton(
          option: option,
          color: buttonColor,
          onTap: isAnswered ? null : () => _handleAnswer(option),
        );
      },
    );
  }

  /// Builds individual answer button with animation
  Widget _buildAnswerButton({
    required int option,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 0.95).animate(
        CurvedAnimation(
          parent: _buttonAnimationController,
          curve: Curves.easeInOut,
        ),
      ),
        child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        elevation: 5,
        child: InkWell(
          onTap: onTap,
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
                color: color == Colors.white
                    ? Colors.purple.shade700
                    : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
