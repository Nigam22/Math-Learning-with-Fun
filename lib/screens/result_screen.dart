import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:uuid/uuid.dart';
import '../models/question_model.dart';
import '../models/game_session.dart';
import '../services/storage_service.dart';
import '../services/ads_service.dart';
import '../services/preferences_service.dart';
import 'start_screen.dart';
import 'quiz_screen.dart';

/// Result screen showing final score and play again option
class ResultScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;
  final Difficulty difficulty;
  final int correctAnswers;
  final int wrongAnswers;
  final int timeSpent;
  // Optional: the questions used in the finished quiz. If provided,
  // "Play Again" will replay the exact same set of questions.
  final List<QuestionModel>? previousQuestions;

  const ResultScreen({
    Key? key,
    required this.score,
    required this.totalQuestions,
    required this.difficulty,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.timeSpent = 0,
    this.previousQuestions,
  }) : super(key: key);

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ConfettiController _confettiController;
  bool _dataSaved = false;
  bool _isAdRemoved = false;

  @override
  void initState() {
    super.initState();
    // Initialize confetti controller
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    // Show confetti if score is good (70% or more)
    if (widget.score >= (widget.totalQuestions * 10 * 0.7)) {
      _confettiController.play();
    }
    // Load ad removal status
    _loadAdRemovalStatus();
    // Save game session and update progress
    _saveGameData();
  }

  /// Load ad removal status
  Future<void> _loadAdRemovalStatus() async {
    final isRemoved = await PreferencesService.isAdRemoved();
    setState(() {
      _isAdRemoved = isRemoved;
    });
    // Load banner ad for result screen (personalized ads allowed)
    if (!isRemoved) {
      await AdsService.loadBannerAd(nonPersonalized: false);
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  /// Save game session and update user progress
  Future<void> _saveGameData() async {
    if (_dataSaved) return;

    try {
      // Create game session
      final session = GameSession(
        sessionId: const Uuid().v4(),
        score: widget.score,
        totalQuestions: widget.totalQuestions,
        difficulty: widget.difficulty.toString().split('.').last,
        timestamp: DateTime.now(),
        correctAnswers: widget.correctAnswers,
        wrongAnswers: widget.wrongAnswers,
        timeSpent: widget.timeSpent,
      );

      // Save session
      await StorageService.saveGameSession(session);

      // Update best score and unlock levels
      await StorageService.updateBestScore(
        widget.difficulty.toString().split('.').last,
        widget.score,
      );

      // Add coins (1 coin per point)
      await StorageService.addCoins(widget.score ~/ 10);

      // Check and unlock badges
      await StorageService.checkAndUnlockBadges(
        widget.difficulty.toString().split('.').last,
        widget.score,
      );

      _dataSaved = true;
      
      // Show interstitial ad after every 3 completed quizzes
      if (!_isAdRemoved) {
        final progress = await StorageService.loadUserProgress();
        final totalGamesPlayed = progress.gamesPlayedEasy +
            progress.gamesPlayedMedium +
            progress.gamesPlayedHard;
        
        if (totalGamesPlayed % 3 == 0 && AdsService.isInterstitialAdReady()) {
          Future.delayed(const Duration(seconds: 1), () async {
            await AdsService.showInterstitialAd();
          });
        }
      }
    } catch (e) {
      print('Error saving game data: $e');
    }
  }

  /// Determines performance message based on score
  String _getPerformanceMessage() {
    final maxScore = widget.totalQuestions * 10;
    final percentage = (widget.score / maxScore) * 100;

    if (percentage >= 90) {
      return 'Amazing! 🌟';
    } else if (percentage >= 70) {
      return 'Great Job! 🎉';
    } else if (percentage >= 50) {
      return 'Good Try! 👍';
    } else {
      return 'Keep Practicing! 💪';
    }
  }

  /// Gets emoji based on performance
  String _getPerformanceEmoji() {
    final maxScore = widget.totalQuestions * 10;
    final percentage = (widget.score / maxScore) * 100;

    if (percentage >= 90) {
      return '🏆';
    } else if (percentage >= 70) {
      return '⭐';
    } else if (percentage >= 50) {
      return '😊';
    } else {
      return '📚';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.green.shade300,
                  Colors.blue.shade400,
                  Colors.purple.shade300,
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
                            // Performance emoji
                            Text(
                              _getPerformanceEmoji(),
                              style: const TextStyle(fontSize: 80),
                            ),
                            const SizedBox(height: 15),
                            // Performance message
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _getPerformanceMessage(),
                                style: GoogleFonts.bubblegumSans(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10.0,
                                      color: Colors.black.withOpacity(0.3),
                                      offset: const Offset(3.0, 3.0),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            // Score card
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
                                    'Your Score',
                                    style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${widget.score}',
                                      style: GoogleFonts.bubblegumSans(
                                        fontSize: 60,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple.shade700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 0),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'out of ${widget.totalQuestions * 10} points',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Play Again button (replay the same quiz if possible)
                            ElevatedButton(
                              onPressed: () {
                                // Replay the previous quiz if we have the questions,
                                // otherwise start a new quiz at the same difficulty.
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => QuizScreen(
                                      difficulty: widget.difficulty,
                                      initialQuestions: widget.previousQuestions,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.purple.shade700,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 10,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.replay, size: 24),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Play Again',
                                    style: GoogleFonts.bubblegumSans(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Get Hint (Rewarded Ad) button - only if ads not removed
                            if (!_isAdRemoved)
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    if (AdsService.isRewardedAdReady()) {
                                      await AdsService.showRewardedAd((reward) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '🎁 You earned +2 coins! Reward: ${reward.amount} ${reward.type}',
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            backgroundColor: Colors.green,
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      });
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Ad is loading, please try again...',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          backgroundColor: Colors.orange,
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '🎁 Watch Ad for +2 Coins',
                                      style: GoogleFonts.bubblegumSans(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 10),
                            // Play Again button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Replay the previous quiz if available,
                                  // otherwise start a new quiz with same difficulty.
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => QuizScreen(
                                        difficulty: widget.difficulty,
                                        initialQuestions: widget.previousQuestions,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  'Play Again',
                                  style: GoogleFonts.bubblegumSans(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Play More button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Start a new quiz with same difficulty but
                                  // different questions (Play More)
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => QuizScreen(
                                        difficulty: widget.difficulty,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  'Play More',
                                  style: GoogleFonts.bubblegumSans(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Home button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const StartScreen(),
                                    ),
                                    (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.purple,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  'Back to Home',
                                  style: GoogleFonts.bubblegumSans(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Banner Ad (only if not removed)
                            if (!_isAdRemoved)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                // Use per-screen banner so result screen can show its
                                // own ad even if another screen is showing a banner.
                                child: AdsService.getBannerAdWidget(useShared: false),
                              ),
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
          // Confetti animation
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
              ],
              numberOfParticles: 30,
              gravity: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
