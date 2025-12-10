import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/age_mode.dart';
import '../services/age_mode_service.dart';
import '../services/mode_service.dart';
import 'kids_mode_screen.dart';
import 'start_screen.dart';

/// Mode selection screen - choose between Kids Mode and Normal Mode
class ModeSelectionScreen extends StatefulWidget {
  final bool showContinueOption;

  const ModeSelectionScreen({
    Key? key,
    this.showContinueOption = false,
  }) : super(key: key);

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                Text(
                  'Choose Your Mode 🎮',
                  style: GoogleFonts.bubblegumSans(
                    fontSize: 44,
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
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 50),
                // Kids Mode Card
                _buildModeCard(
                  title: '👶 Kids Mode',
                  description: 'Ages 3–7\nFun with emojis!',
                  backgroundColor: Colors.green.shade400,
                  onTap: () => _selectMode(context, AppMode.kidsMode, 5),
                ),
                const SizedBox(height: 30),
                // Normal Mode Card
                _buildModeCard(
                  title: '🧮 Normal Mode',
                  description: 'Ages 8+\nMath Challenge',
                  backgroundColor: Colors.blue.shade400,
                  onTap: () => _selectMode(context, AppMode.normalMode, 12),
                ),
                const Spacer(),
                // Continue button (if returning user)
                if (widget.showContinueOption)
                  Column(
                    children: [
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _continueLast(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.purple.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 8,
                          ),
                          child: Text(
                            'Continue Last Game 🔄',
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
    );
  }

  /// Build mode selection card
  Widget _buildModeCard({
    required String title,
    required String description,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: GoogleFonts.bubblegumSans(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            Text(
              description,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }

  /// Select mode and navigate
  Future<void> _selectMode(
    BuildContext context,
    AppMode mode,
    int defaultAge,
  ) async {
    // Save mode selection
    final modeString = mode == AppMode.kidsMode ? ModeService.MODE_KIDS : ModeService.MODE_NORMAL;
    await ModeService.setSelectedMode(modeString);
    
    // Also save age info for compatibility
    final ageInfo = AgeInfo(
      age: defaultAge,
      mode: mode,
      selectedAt: DateTime.now(),
    );
    await AgeModeService.saveAgeInfo(ageInfo);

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

  /// Continue with last selected mode
  Future<void> _continueLast(BuildContext context) async {
    final ageInfo = await AgeModeService.loadAgeInfo();

    if (ageInfo != null && mounted) {
      if (ageInfo.mode == AppMode.kidsMode) {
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
