import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/question_model.dart';
import 'quiz_screen.dart';

/// Screen for selecting quiz difficulty level
class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Gradient background
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.orange.shade300,
              Colors.pink.shade400,
              Colors.purple.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                Text(
                  'Choose Difficulty',
                  style: GoogleFonts.bubblegumSans(
                    fontSize: 42,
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
                const SizedBox(height: 60),
                // Easy difficulty button
                _buildDifficultyButton(
                  context,
                  label: '🟢 EASY',
                  description: 'Addition & Subtraction (1-10)',
                  color: Colors.green,
                  difficulty: Difficulty.easy,
                ),
                const SizedBox(height: 25),
                // Medium difficulty button
                _buildDifficultyButton(
                  context,
                  label: '🟡 MEDIUM',
                  description: 'Multiplication & Division (1-20)',
                  color: Colors.orange,
                  difficulty: Difficulty.medium,
                ),
                const SizedBox(height: 25),
                // Hard difficulty button
                _buildDifficultyButton(
                  context,
                  label: '🔴 HARD',
                  description: 'Mixed Operations (1-50)',
                  color: Colors.red,
                  difficulty: Difficulty.hard,
                ),
                const SizedBox(height: 40),
                // Back button
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    '⬅ Back',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a difficulty selection button with bounce animation on tap
  Widget _buildDifficultyButton(
    BuildContext context, {
    required String label,
    required String description,
    required Color color,
    required Difficulty difficulty,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        width: 320,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              // Navigate to quiz screen with selected difficulty
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizScreen(difficulty: difficulty),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    label,
                    style: GoogleFonts.bubblegumSans(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
