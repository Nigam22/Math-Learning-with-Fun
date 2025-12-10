import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/age_mode.dart';
import '../services/age_mode_service.dart';
import 'start_screen.dart';
import 'kids_mode_screen.dart';

/// Screen for selecting user age and app mode
class AgeSelectionScreen extends StatefulWidget {
  const AgeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<AgeSelectionScreen> createState() => _AgeSelectionScreenState();
}

class _AgeSelectionScreenState extends State<AgeSelectionScreen> {
  int selectedAge = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade300,
              Colors.blue.shade400,
              Colors.pink.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    'Welcome! 👋',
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
                  const SizedBox(height: 20),
                  // Subtitle
                  Text(
                    'How old are you?',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Age display
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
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
                          'I am',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$selectedAge',
                          style: GoogleFonts.bubblegumSans(
                            fontSize: 70,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'years old',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Age slider
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Slider(
                          value: selectedAge.toDouble(),
                          min: 3,
                          max: 18,
                          divisions: 15,
                          activeColor: Colors.amber,
                          inactiveColor: Colors.white.withOpacity(0.3),
                          onChanged: (value) {
                            setState(() => selectedAge = value.toInt());
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '3 👶 Kids (3-7) | 🧮 Normal (8+) 18',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Mode indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selectedAge < 8
                          ? Colors.green.shade400
                          : Colors.blue.shade400,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      selectedAge < 8
                          ? '👶 Kids Mode - Fun & Colorful!'
                          : '🧮 Normal Mode - Math Challenge',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Start button
                  ElevatedButton(
                    onPressed: () => _startApp(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.purple.shade700,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 10,
                    ),
                    child: Text(
                      'Let\'s Go! 🚀',
                      style: GoogleFonts.bubblegumSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Start app with selected age
  Future<void> _startApp(BuildContext context) async {
    final mode = AgeModeService.getModeFromAge(selectedAge);
    final ageInfo = AgeInfo(
      age: selectedAge,
      mode: mode,
      selectedAt: DateTime.now(),
    );

    // Save age info
    await AgeModeService.saveAgeInfo(ageInfo);

    // Navigate to appropriate mode
    if (mounted) {
      if (mode == AppMode.kidsMode) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const KidsModeScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const StartScreen()),
        );
      }
    }
  }
}
