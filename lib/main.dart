import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/mode_service.dart';
import 'services/localization_service.dart';
import 'services/ads_service.dart';
import 'services/purchase_service.dart';
import 'services/sound_service.dart';
import 'screens/mode_selection_screen.dart';
import 'screens/kids_mode_screen.dart';
import 'screens/start_screen.dart';

/// Global language notifier for real-time language changes
final ValueNotifier<Language> languageNotifier = ValueNotifier(Language.en);

/// Main entry point of the Math Fun Quiz app
Future<void> main() async {
  try {
    // Ensure Flutter bindings are initialized
    WidgetsFlutterBinding.ensureInitialized();
    
    // ONLY essential blocking initialization - portrait orientation
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (e) {
      print('⚠️ Orientation warning: $e');
    }
    
    // Start app immediately - initialize services in background
    runApp(const MathFunQuizApp());
    
    // Initialize heavy services in background (non-blocking)
    _initializeServicesInBackground();
  } catch (e, stackTrace) {
    print('🚨 CRITICAL ERROR in main(): $e');
    print(stackTrace);
    runApp(const ErrorApp());
  }
}

/// Initialize heavy services in background without blocking UI
void _initializeServicesInBackground() {
  // Run all initializations asynchronously without blocking
  Future.microtask(() async {
    // Sound service (critical for UX)
    try {
      await SoundService.init();
      print('✅ Sound service initialized');
    } catch (e) {
      print('⚠️ Sound service warning: $e');
    }
    
    // Language preference
    try {
      final language = await LocalizationService.getCurrentLanguage();
      languageNotifier.value = language;
      LocalizationService.setCurrentLanguage(language);
    } catch (e) {
      print('⚠️ Language warning: $e');
      languageNotifier.value = Language.en;
    }
    
    // AdMob (can load later)
    try {
      await AdsService.initialize();
      print('✅ AdMob initialized');
    } catch (e) {
      print('⚠️ AdMob warning: $e');
    }
    
    // Purchase service (can load later)
    try {
      await PurchaseService.initialize();
      print('✅ Purchase service initialized');
    } catch (e) {
      print('⚠️ Purchase service warning: $e');
    }
  });
}

/// Fallback error widget if app fails to initialize
class ErrorApp extends StatelessWidget {
  const ErrorApp({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Container(
          color: Colors.red,
          child: const Center(
            child: Text(
              'App Failed to Load\n\nCheck console logs',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}

/// Root widget of the application
class MathFunQuizApp extends StatefulWidget {
  const MathFunQuizApp({Key? key}) : super(key: key);

  @override
  State<MathFunQuizApp> createState() => _MathFunQuizAppState();
}

class _MathFunQuizAppState extends State<MathFunQuizApp> with WidgetsBindingObserver {
  final _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Start background music immediately without delay
    _startBackgroundMusicIfEnabled();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _soundService.stopBackgroundMusic();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        // App came to foreground - restart music if enabled
        _startBackgroundMusicIfEnabled();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App went to background - stop music
        _soundService.stopBackgroundMusic();
        break;
    }
  }

  Future<void> _startBackgroundMusicIfEnabled() async {
    try {
      print('🎵 Attempting to start background music...');
      print('🎵 Background music enabled: ${SoundService.backgroundMusicEnabled}');
      if (SoundService.backgroundMusicEnabled) {
        await _soundService.startBackgroundMusic();
        print('✅ Background music started successfully');
      } else {
        print('⚠️ Background music is disabled in settings');
      }
    } catch (e) {
      print('❌ Error starting background music: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Wrap with Listener for global tap sounds (optimized)
    return Listener(
      onPointerDown: (_) {
        // Play tap sound without blocking UI
        SoundService().playTapSound();
      },
      behavior: HitTestBehavior.translucent,
      child: MaterialApp(
        title: 'Math Fun Quiz',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: ThemeData(
            primarySwatch: Colors.purple,
            useMaterial3: true,
            brightness: Brightness.light,
            textTheme: const TextTheme(
              displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              bodyLarge: TextStyle(fontSize: 16),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        home: const HomeRouter(),
      ),
    );
  }
}

/// Widget that routes to the correct home screen based on saved mode
class HomeRouter extends StatefulWidget {
  const HomeRouter({Key? key}) : super(key: key);

  @override
  State<HomeRouter> createState() => _HomeRouterState();
}

class _HomeRouterState extends State<HomeRouter> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getSafeMode(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show beautiful custom splash screen instead of black screen
          return const CustomSplashScreen();
        }

        // Handle errors
        if (snapshot.hasError) {
          print('⚠️ HomeRouter error: ${snapshot.error}');
          return const ModeSelectionScreen(showContinueOption: false);
        }

        try {
          // No mode selected yet - show mode selection
          if (!snapshot.hasData || snapshot.data == null) {
            return const ModeSelectionScreen(showContinueOption: false);
          }

          // Route to the appropriate home screen
          final mode = snapshot.data;
          if (mode == ModeService.MODE_KIDS) {
            return const KidsModeScreen();
          } else {
            return const StartScreen();
          }
        } catch (e) {
          print('🚨 Error loading screen: $e');
          return const ModeSelectionScreen(showContinueOption: false);
        }
      },
    );
  }

  /// Safe mode getter with error handling
  Future<String?> _getSafeMode() async {
    try {
      return await ModeService.getSelectedMode();
    } catch (e) {
      print('Error getting mode: $e');
      return null;
    }
  }
}

/// Custom lightweight splash screen with purple gradient
class CustomSplashScreen extends StatelessWidget {
  const CustomSplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade400,
              Colors.blue.shade400,
              Colors.purple.shade300,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App icon with shadow
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: SizedBox(
                  width: 160,
                  height: 160,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/icon/icon.png',
                      width: 160,
                      height: 160,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback if icon fails to load
                        return Container(
                          width: 160,
                          height: 160,
                          color: Colors.white,
                          child: Icon(
                            Icons.calculate,
                            size: 80,
                            color: Colors.purple.shade600,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // App name
              Text(
                'Math Quiz',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'with fun challenges',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 50),
              // Loading indicator
              SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
