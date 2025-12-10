import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/preferences_service.dart';
import '../services/mode_service.dart';
import '../services/storage_service.dart';
import '../services/localization_service.dart';
import '../services/purchase_service.dart';
import '../services/sound_service.dart';
import 'mode_selection_screen.dart';
import '../main.dart';

/// Settings screen with all user preferences and options
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool isSoundEnabled;
  late bool isBackgroundMusicEnabled;
  late Language selectedLanguage;
  late String currentMode;
  bool isLoading = true;
  bool _isAdRemoved = false;
  bool _isPurchasing = false;
  @override
  void initState() {
    super.initState();
    // Start with the current app language (main.dart sets languageNotifier)
    selectedLanguage = languageNotifier.value;
    // Load preferences asynchronously
    _loadSettings();

    // Listen for language changes made elsewhere in the app
    languageNotifier.addListener(() {
      if (mounted) {
        setState(() {
          selectedLanguage = languageNotifier.value;
        });
      }
    });
  }

  Future<void> _loadSettings() async {
    try {
      final sound = await PreferencesService.isSoundEnabled();
      final bg = await PreferencesService.isBackgroundMusicEnabled();
      final mode = await ModeService.getSelectedMode() ?? ModeService.MODE_NORMAL;
      final adRemoved = await PreferencesService.isAdRemoved();
      if (mounted) {
        setState(() {
          isSoundEnabled = sound;
          isBackgroundMusicEnabled = bg;
          currentMode = mode;
          _isAdRemoved = adRemoved;
          isLoading = false;
        });
        // If background music preference is already enabled, try to start it.
        if (bg) {
          try {
            await SoundService().startBackgroundMusic();
          } catch (e) {
            print('Error starting background music on load: $e');
          }
        }
      }
    } catch (e) {
      // Fallback defaults
      if (mounted) {
        setState(() {
          isSoundEnabled = true;
          isBackgroundMusicEnabled = false;
          currentMode = ModeService.MODE_NORMAL;
          _isAdRemoved = false;
          isLoading = false;
        });
      }
    }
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
              Colors.purple.shade300,
              Colors.blue.shade400,
              Colors.pink.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with back button — make title flexible to avoid overflow
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '⚙️ ${LocalizationService.t('settings', language: selectedLanguage)}',
                          style: GoogleFonts.bubblegumSans(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                // Settings list
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Sound toggle
                        _buildSettingCard(
                          icon: Icons.music_note,
                          title: '🔊 ${LocalizationService.t('sound', language: selectedLanguage)}',
                          widget: Switch(
                            value: isSoundEnabled,
                            onChanged: (value) async {
                              setState(() => isSoundEnabled = value);
                              await SoundService.setSoundEnabled(value);
                              // Test the sound when enabled
                              if (value) {
                                SoundService().playCorrectSound();
                              }
                              _showToast(value ? '🔊 ${LocalizationService.t('sound_on', language: selectedLanguage)}' : '🔇 ${LocalizationService.t('sound_off', language: selectedLanguage)}');
                            },
                            activeThumbColor: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 15),
                        // (Dark mode removed)
                        // Background music toggle
                        _buildSettingCard(
                          icon: Icons.headphones,
                          title: '🎵 ${LocalizationService.t('background_music', language: selectedLanguage)}',
                          widget: Switch(
                            value: isBackgroundMusicEnabled,
                            onChanged: (value) async {
                              setState(() => isBackgroundMusicEnabled = value);
                              // Persist and try to start/stop music. Some devices
                              // may not start automatically, so call startBackgroundMusic
                              // explicitly as a fallback when enabling.
                              await SoundService.setBackgroundMusicEnabled(value);
                              if (value) {
                                try {
                                  await SoundService().startBackgroundMusic();
                                } catch (e) {
                                  print('Background music start fallback error: $e');
                                }
                              }
                              _showToast(value ? '🎵 Music ON' : '🔇 Music OFF');
                            },
                            activeThumbColor: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 15),
                        // Language selection
                        _buildLanguageCard(),
                        const SizedBox(height: 15),
                        // Current Mode Display
                        _buildCurrentModeCard(),
                        const SizedBox(height: 15),
                        // Change Mode Button
                        _buildChangeModeCard(),
                        const SizedBox(height: 15),
                        // Reset progress button
                        _buildResetProgressCard(),
                        const SizedBox(height: 15),
                        // Remove Ads button (if not already removed)
                        if (!_isAdRemoved) _buildRemoveAdsCard(),
                        if (!_isAdRemoved) const SizedBox(height: 15),
                        // Restore Purchases button
                        _buildRestorePurchasesCard(),
                        const SizedBox(height: 15),
                        // About app card
                        _buildAboutCard(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Back to home button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.purple.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.home, size: 24),
                        const SizedBox(width: 10),
                        Text(
                          LocalizationService.t('home', language: selectedLanguage),
                          style: GoogleFonts.bubblegumSans(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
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

  /// Build a settings card with icon and toggle/widget
  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required Widget widget,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.amber.shade700, size: 28),
                ),
                const SizedBox(width: 15),
                // Make title flexible and wrap if needed to avoid overflow on
                // small screens or when language strings are long.
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // Ensure the right-side widget doesn't push content; constrain its size
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: widget,
          ),
        ],
      ),
    );
  }

  /// Build language selection card
  Widget _buildLanguageCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.language,
                  color: Colors.green.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              Text(
                '🗣️ ${LocalizationService.t('language', language: selectedLanguage)}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // Language options
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Language.values.map((lang) {
              final isSelected = lang == selectedLanguage;
              return GestureDetector(
                onTap: () async {
                  setState(() => selectedLanguage = lang);
                  await PreferencesService.setLanguage(lang.toString().split('.').last);
                  LocalizationService.setCurrentLanguage(lang);
                  languageNotifier.value = lang;
                  _showToast('Language: ${LocalizationService.getLanguageName(lang)}');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.green.shade400 : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? Colors.green.shade700 : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    '${LocalizationService.getLanguageFlag(lang)} ${LocalizationService.getLanguageName(lang)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Build current mode display card
  Widget _buildCurrentModeCard() {
    final modeText = currentMode == ModeService.MODE_KIDS ? '🧸 Kids Mode' : '🧮 Normal Mode';
    final modeColor = currentMode == ModeService.MODE_KIDS ? Colors.green : Colors.blue;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: modeColor.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: modeColor.shade200,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: modeColor.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.info,
              color: modeColor.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocalizationService.t('current_mode', language: selectedLanguage),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  modeText,
                  style: GoogleFonts.bubblegumSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: modeColor.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build change mode button card
  Widget _buildChangeModeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.orange.shade200,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.swap_horiz,
              color: Colors.orange.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              '🔄 ${LocalizationService.t('change_mode', language: selectedLanguage)}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
              softWrap: true,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: ElevatedButton(
              onPressed: () async {
                await ModeService.clearSelectedMode();
                if (mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ModeSelectionScreen(
                        showContinueOption: false,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                LocalizationService.t('change_mode', language: selectedLanguage),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build reset progress card
  Widget _buildResetProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.red.shade200,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.refresh,
                  color: Colors.red.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              Text(
                '🧹 ${LocalizationService.t('reset_progress', language: selectedLanguage)}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _showResetConfirmation,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              LocalizationService.t('reset', language: selectedLanguage),
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build Remove Ads card
  Widget _buildRemoveAdsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.purple.shade200,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.block_flipped,
                  color: Colors.purple.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🎯 Remove Ads',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹99 - Ad-free forever',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _isPurchasing ? null : () => _purchaseRemoveAds(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: _isPurchasing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Buy',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Build Restore Purchases card
  Widget _buildRestorePurchasesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.teal.shade200,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.restore,
                    color: Colors.teal.shade700,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '🔄 ${LocalizationService.t('restore_purchases', language: selectedLanguage)}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: ElevatedButton(
              onPressed: _isPurchasing ? null : () => _restorePurchases(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isPurchasing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      LocalizationService.t('restore', language: selectedLanguage),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build about app card
  Widget _buildAboutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.blue.shade200,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.info,
              color: Colors.blue.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ℹ️ ${LocalizationService.t('about', language: selectedLanguage)}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Math Fun Quiz v2.0\nEducation for Kids (3-12)',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Show reset confirmation dialog
  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          LocalizationService.t('reset_confirmation', language: selectedLanguage),
          style: GoogleFonts.bubblegumSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: Text(
          LocalizationService.t('reset_message', language: selectedLanguage),
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.grey.shade700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              LocalizationService.t('cancel', language: selectedLanguage),
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await StorageService.resetProgress();
              if (mounted) {
                Navigator.pop(context);
                _showToast('✅ Progress reset!');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              LocalizationService.t('reset', language: selectedLanguage),
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  /// Show beautiful toast message to the user
  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.purple.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
        elevation: 6,
      ),
    );
  }

  /// Purchase Remove Ads
  Future<void> _purchaseRemoveAds() async {
    setState(() => _isPurchasing = true);
    try {
      final product = PurchaseService.getRemoveAdsProduct();
      if (product == null) {
        _showToast('❌ Product not available');
        return;
      }

      final success = await PurchaseService.purchaseRemoveAds();
      if (success) {
        await PreferencesService.setAdRemoved(true);
        setState(() {
          _isAdRemoved = true;
        });
        _showToast('✅ Ads removed! Enjoy ad-free experience!');
      } else {
        _showToast('❌ Purchase failed');
      }
    } catch (e) {
      _showToast('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isPurchasing = false);
      }
    }
  }

  /// Restore Purchases
  Future<void> _restorePurchases() async {
    setState(() => _isPurchasing = true);
    try {
      await PurchaseService.restorePurchases();
      final isRemoved = await PreferencesService.isAdRemoved();
      setState(() {
        _isAdRemoved = isRemoved;
      });
      if (isRemoved) {
        _showToast('✅ Purchases restored!');
      } else {
        _showToast('ℹ️ No purchases found');
      }
    } catch (e) {
      _showToast('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isPurchasing = false);
      }
    }
  }

}
