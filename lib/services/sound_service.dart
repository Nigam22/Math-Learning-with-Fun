import 'package:just_audio/just_audio.dart';
import 'preferences_service.dart';

/// Service for managing sound effects and background music (Kids 3-8 years)
class SoundService {
  static final SoundService _instance = SoundService._internal();
  static bool _soundEnabled = true;
  static bool _backgroundMusicEnabled = true; // Default ON for kids

  late AudioPlayer _soundEffectPlayer;
  late AudioPlayer _backgroundMusicPlayer;
  late AudioPlayer _correctSoundPlayer;
  late AudioPlayer _wrongSoundPlayer;
  late AudioPlayer _completeSoundPlayer;

  factory SoundService() {
    return _instance;
  }

  SoundService._internal() {
    _soundEffectPlayer = AudioPlayer();
    _backgroundMusicPlayer = AudioPlayer();
    _correctSoundPlayer = AudioPlayer();
    _wrongSoundPlayer = AudioPlayer();
    _completeSoundPlayer = AudioPlayer();
    // Set initial volume - comfortable levels
    _soundEffectPlayer.setVolume(0.35); // 35% volume for tap sounds
    _correctSoundPlayer.setVolume(0.6); // 60% volume for correct
    _wrongSoundPlayer.setVolume(0.5); // 50% volume for wrong
    _completeSoundPlayer.setVolume(0.7); // 70% volume for celebration
    _backgroundMusicPlayer.setVolume(0.1); // 10% volume for background music
    // Preload all sound effects for better performance
    _preloadSounds();
  }
  
  // Timestamp until which global tap sound should be suppressed. This prevents
  // the global tap sound from overlapping with deliberate option sounds.
  DateTime _tapSuppressedUntil = DateTime.fromMillisecondsSinceEpoch(0);
  
  /// Suppress global tap sound for [duration]. Useful when playing a more
  /// important sound (like correct/wrong) so they don't overlap.
  void suppressTapFor(Duration duration) {
    _tapSuppressedUntil = DateTime.now().add(duration);
  }
  
  /// Play the short tap sound for general UI taps. This will not play when
  /// suppressed (see [_tapSuppressedUntil]) or when sound is disabled.
  Future<void> playTapSound() async {
    if (!_soundEnabled) return;
    if (DateTime.now().isBefore(_tapSuppressedUntil)) return;
    try {
      final audioSource = AudioSource.asset('assets/sounds/tap.mp3');
      await _soundEffectPlayer.setAudioSource(audioSource);
      await _soundEffectPlayer.setVolume(0.25); // quieter tap
      await _soundEffectPlayer.seek(Duration.zero);
      await _soundEffectPlayer.play();
    } catch (e, stackTrace) {
      print('❌ Tap sound error: ${e.toString()}');
      print('Stack trace: $stackTrace');
    }
  }

  /// Preload all sounds to reduce lag
  Future<void> _preloadSounds() async {
    try {
      // Preload tap sound
      final tapSource = AudioSource.asset('assets/sounds/tap.mp3');
      await _soundEffectPlayer.setAudioSource(tapSource);
      
      // Preload correct sound
      final correctSource = AudioSource.asset('assets/sounds/correct.mp3');
      await _correctSoundPlayer.setAudioSource(correctSource);
      
      // Preload wrong sound
      final wrongSource = AudioSource.asset('assets/sounds/wrong.mp3');
      await _wrongSoundPlayer.setAudioSource(wrongSource);
      
      // Preload complete sound
      final completeSource = AudioSource.asset('assets/sounds/complete.mp3');
      await _completeSoundPlayer.setAudioSource(completeSource);
      
      print('✅ All sounds preloaded successfully');
    } catch (e) {
      print('⚠️ Error preloading sounds: $e');
    }
  }

  /// Initialize sound service from preferences
  static Future<void> init() async {
    try {
      _soundEnabled = await PreferencesService.isSoundEnabled();
      _backgroundMusicEnabled = await PreferencesService.isBackgroundMusicEnabled();
      
      print('🔊 Sound Service Initialized:');
      print('   - Sound Effects: ${_soundEnabled ? "ON" : "OFF"}');
      print('   - Background Music: ${_backgroundMusicEnabled ? "ON" : "OFF"}');
      
      // Auto-start background music if enabled
      if (_backgroundMusicEnabled) {
        _instance.startBackgroundMusic();
      }
    } catch (e) {
      print('Error initializing sound service: $e');
      _soundEnabled = true;
      _backgroundMusicEnabled = true; // Enable by default on error
    }
  }

  /// Get sound enabled status
  static bool get soundEnabled => _soundEnabled;
  static set soundEnabled(bool value) => _soundEnabled = value;

  /// Get background music enabled status
  static bool get backgroundMusicEnabled => _backgroundMusicEnabled;
  static set backgroundMusicEnabled(bool value) => _backgroundMusicEnabled = value;

  /// Play correct answer sound (positive ding - kid-friendly)
  Future<void> playCorrectSound() async {
    print('🎵 playCorrectSound called, soundEnabled: $_soundEnabled');
    if (!_soundEnabled) {
      print('⚠️ Sound is disabled, skipping');
      return;
    }
    try {
      print('🎵 Playing correct.mp3...');
      await _correctSoundPlayer.seek(Duration.zero);
      _correctSoundPlayer.play(); // Non-blocking for performance
      print('✅ Correct sound triggered');
    } catch (e) {
      print('❌ Correct sound error: ${e.toString()}');
      _playHapticFeedback();
    }
  }
  

  /// Play wrong answer sound (gentle error - kid-friendly)
  Future<void> playWrongSound() async {
    print('🎵 playWrongSound called, soundEnabled: $_soundEnabled');
    if (!_soundEnabled) {
      print('⚠️ Sound is disabled, skipping');
      return;
    }
    try {
      print('🎵 Playing wrong.mp3...');
      await _wrongSoundPlayer.seek(Duration.zero);
      _wrongSoundPlayer.play(); // Non-blocking for performance
      print('❌ Wrong sound triggered');
    } catch (e) {
      print('❌ Wrong sound error: ${e.toString()}');
      _playHapticFeedback();
    }
  }

  /// Play quiz complete sound (celebration sound)
  Future<void> playCompleteSound() async {
    print('🎵 playCompleteSound called, soundEnabled: $_soundEnabled');
    if (!_soundEnabled) {
      print('⚠️ Sound is disabled, skipping');
      return;
    }
    try {
      print('🎵 Playing complete.mp3 with 2s delay...');
      // Delay playback by 2 seconds as requested (start 2s after quiz complete)
      await Future.delayed(const Duration(seconds: 2));
      await _completeSoundPlayer.seek(Duration.zero);
      _completeSoundPlayer.play(); // Non-blocking for performance
      print('🎉 Complete sound triggered');
    } catch (e) {
      print('❌ Complete sound error: ${e.toString()}');
      _playHapticFeedback();
    }
  }

  /// Start background music (for Kids Mode - looping)
  Future<void> startBackgroundMusic() async {
    print('🎵 startBackgroundMusic called, backgroundMusicEnabled: $_backgroundMusicEnabled');
    if (!_backgroundMusicEnabled) {
      print('⚠️ Background music is disabled in settings');
      return;
    }
    try {
      print('🎵 Attempting to play background.mp3...');
      // Create a fresh audio source
      final audioSource = AudioSource.asset('assets/sounds/background.mp3');
      await _backgroundMusicPlayer.setAudioSource(audioSource);
      await _backgroundMusicPlayer.setLoopMode(LoopMode.one);
      await _backgroundMusicPlayer.setVolume(0.1); // 10% volume (soft background)
      await _backgroundMusicPlayer.play();
      print('🎵 Playing background music - SUCCESS');
    } catch (e, stackTrace) {
      // Fallback: Just continue without music
      print('❌ Background music error: ${e.toString()}');
      print('Stack trace: $stackTrace');
    }
  }

  /// Stop background music
  Future<void> stopBackgroundMusic() async {
    try {
      await _backgroundMusicPlayer.stop();
    } catch (e) {
      print('Error stopping background music: $e');
    }
  }

  /// Haptic feedback as fallback (vibration on device)
  void _playHapticFeedback() {
    // Haptic feedback will work on physical devices
    // No action needed here - just for future enhancement
  }

  /// Set sound enabled globally
  static Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    print('🔊 Sound Effects: ${enabled ? "ON" : "OFF"}');
    try {
      await PreferencesService.setSoundEnabled(enabled);
    } catch (e) {
      print('Error saving sound preference: $e');
    }
  }

  /// Set background music enabled globally
  static Future<void> setBackgroundMusicEnabled(bool enabled) async {
    _backgroundMusicEnabled = enabled;
    print('🎵 Background Music: ${enabled ? "ON" : "OFF"}');
    try {
      await PreferencesService.setBackgroundMusicEnabled(enabled);
      // If turning on, start music for current instance
      if (enabled) {
        _instance.startBackgroundMusic();
      } else {
        _instance.stopBackgroundMusic();
      }
    } catch (e) {
      print('Error saving background music preference: $e');
    }
  }

  /// Dispose resources
  Future<void> dispose() async {
    try {
      await _soundEffectPlayer.dispose();
      await _correctSoundPlayer.dispose();
      await _wrongSoundPlayer.dispose();
      await _completeSoundPlayer.dispose();
      await _backgroundMusicPlayer.dispose();
    } catch (e) {
      print('Error disposing sound service: $e');
    }
  }
}
