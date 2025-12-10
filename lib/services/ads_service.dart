import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Service for managing AdMob ads (Banner, Interstitial, Rewarded)
class AdsService {
  // Ad Unit IDs - Replace with your actual AdMob IDs
  // For testing, use test IDs provided by Google
  static const String bannerAdUnitId = 'ca-app-pub-3897206764213087/3309366255'; // Test Banner
  static const String interstitialAdUnitId = 'ca-app-pub-3897206764213087/9491631224'; // Test Interstitial
  static const String rewardedAdUnitId = 'ca-app-pub-3897206764213087/2012311040'; // Test Rewarded

  static BannerAd? _bannerAd;
  static InterstitialAd? _interstitialAd;
  static RewardedAd? _rewardedAd;

  static bool _isBannerAdReady = false;
  // Track whether the main banner ad is currently attached to the widget tree.
  static bool _bannerAdInUse = false;
  static bool _isInterstitialAdReady = false;
  static bool _isRewardedAdReady = false;

  /// Initialize Google Mobile Ads SDK
  static Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      print('Warning: AdMob initialization failed: $e');
      // Don't throw - continue without ads
    }
  }

  /// Load Banner Ad
  static Future<void> loadBannerAd({bool nonPersonalized = false}) async {
    try {
      print('📱 Loading Banner Ad (nonPersonalized: $nonPersonalized)...');
      if (nonPersonalized) {
        // Set non-personalized ads for kids mode
        final requestConfig = RequestConfiguration(
          tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes,
        );
        MobileAds.instance.updateRequestConfiguration(requestConfig);
      }

      _bannerAd = BannerAd(
        adUnitId: bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            _isBannerAdReady = true;
            print('✅ Banner Ad loaded successfully!');
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            _bannerAd = null;
            _isBannerAdReady = false;
            print('❌ Banner Ad failed to load: ${error.message}');
            print('   Error code: ${error.code}');
            print('   Error domain: ${error.domain}');
          },
          onAdOpened: (Ad ad) {
            print('👁 Banner Ad opened');
          },
          onAdClosed: (Ad ad) {
            print('❌ Banner Ad closed');
          },
          onAdImpression: (Ad ad) {
            print('👀 Banner Ad impression recorded');
          },
        ),
      );

      await _bannerAd!.load();
    } catch (e) {
      print('❌ Error loading banner ad: $e');
      _isBannerAdReady = false;
    }
  }

  /// Get Banner Ad widget.
  ///
  /// If [useShared] is true (default), the method will return a widget
  /// wrapping the preloaded shared banner ad if available and not already
  /// attached. If the shared banner is currently in use, it returns null.
  ///
  /// If [useShared] is false, the method creates a new BannerAd instance,
  /// starts loading it and returns a widget that will dispose the ad when
  /// the widget is removed. Use this when you want the banner to be visible
  /// on multiple screens simultaneously (each screen gets its own BannerAd).
  static Widget? getBannerAdWidget({bool useShared = true}) {
    if (useShared) {
      if (_isBannerAdReady && _bannerAd != null && !_bannerAdInUse) {
        // Return a wrapper that marks the banner as in-use while mounted.
        return _BannerAdHolder(ad: _bannerAd!, isMain: true);
      }
      // If the main banner is already attached elsewhere, return null to avoid
      // inserting the same AdWidget twice (which throws at runtime).
      return null;
    }

    // Create a new BannerAd for this caller so multiple screens can show
    // banners simultaneously without sharing the same BannerAd instance.
    try {
      final ad = BannerAd(
        adUnitId: bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            // no-op: widget will show once loaded
          },
          onAdFailedToLoad: (ad, error) {
            try {
              ad.dispose();
            } catch (_) {}
          },
        ),
      );

      // Start loading immediately. The returned AdWidget will show when ready.
      ad.load();
      return _BannerAdHolder(ad: ad, isMain: false);
    } catch (e) {
      print('Error creating per-screen banner ad: $e');
      return null;
    }
  }



  /// Check if banner ad is ready
  static bool isBannerAdReady() => _isBannerAdReady && _bannerAd != null;

  /// Load Interstitial Ad
  static Future<void> loadInterstitialAd() async {
    try {
      print('📱 Loading Interstitial Ad...');
      InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            _interstitialAd = ad;
            _isInterstitialAdReady = true;
            print('✅ Interstitial Ad loaded successfully!');
            _setInterstitialAdListener();
          },
          onAdFailedToLoad: (LoadAdError error) {
            _isInterstitialAdReady = false;
            _interstitialAd = null;
            print('❌ Interstitial Ad failed to load: ${error.message}');
            print('   Error code: ${error.code}');
          },
        ),
      );
    } catch (e) {
      print('❌ Error loading interstitial ad: $e');
      _isInterstitialAdReady = false;
    }
  }

  /// Set up interstitial ad event listeners
  static void _setInterstitialAdListener() {
    _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (InterstitialAd ad) {},
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        ad.dispose();
        _interstitialAd = null;
        _isInterstitialAdReady = false;
        // Load next interstitial ad
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        ad.dispose();
        _interstitialAd = null;
        _isInterstitialAdReady = false;
      },
      onAdImpression: (InterstitialAd ad) {},
    );
  }

  /// Show Interstitial Ad
  static Future<void> showInterstitialAd() async {
    if (_isInterstitialAdReady && _interstitialAd != null) {
      try {
        await _interstitialAd!.show();
      } catch (e) {
        print('Error showing interstitial ad: $e');
      }
    }
  }

  /// Check if interstitial ad is ready
  static bool isInterstitialAdReady() => _isInterstitialAdReady && _interstitialAd != null;

  /// Load Rewarded Ad
  static Future<void> loadRewardedAd() async {
    try {
      print('📱 Loading Rewarded Ad...');
      RewardedAd.load(
        adUnitId: rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            _rewardedAd = ad;
            _isRewardedAdReady = true;
            print('✅ Rewarded Ad loaded successfully!');
            _setRewardedAdListener();
          },
          onAdFailedToLoad: (LoadAdError error) {
            _isRewardedAdReady = false;
            _rewardedAd = null;
            print('❌ Rewarded Ad failed to load: ${error.message}');
            print('   Error code: ${error.code}');
          },
        ),
      );
    } catch (e) {
      print('❌ Error loading rewarded ad: $e');
      _isRewardedAdReady = false;
    }
  }

  /// Set up rewarded ad event listeners
  static void _setRewardedAdListener() {
    _rewardedAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (RewardedAd ad) {},
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        _rewardedAd = null;
        _isRewardedAdReady = false;
        // Load next rewarded ad
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        _rewardedAd = null;
        _isRewardedAdReady = false;
      },
      onAdImpression: (RewardedAd ad) {},
    );
  }

  /// Show Rewarded Ad with callback
  static Future<void> showRewardedAd(
      void Function(RewardItem) onUserEarnedReward) async {
    if (_isRewardedAdReady && _rewardedAd != null) {
      try {
        await _rewardedAd!.show(
          onUserEarnedReward: (ad, reward) {
            onUserEarnedReward(reward);
          },
        );
      } catch (e) {
        print('Error showing rewarded ad: $e');
      }
    }
  }

  /// Show Rewarded Ad simplified (with only reward callback)
  static Future<void> showRewardedAdSimple(
      void Function(RewardItem) onUserEarnedReward) async {
    if (_isRewardedAdReady && _rewardedAd != null) {
      try {
        await _rewardedAd!.show(
          onUserEarnedReward: (ad, reward) {
            onUserEarnedReward(reward);
          },
        );
      } catch (e) {
        print('Error showing rewarded ad: $e');
      }
    }
  }

  /// Check if rewarded ad is ready
  static bool isRewardedAdReady() => _isRewardedAdReady && _rewardedAd != null;

  /// Dispose all ads
  static Future<void> disposeAllAds() async {
    await _bannerAd?.dispose();
    await _interstitialAd?.dispose();
    await _rewardedAd?.dispose();

    _bannerAd = null;
    _interstitialAd = null;
    _rewardedAd = null;

    _isBannerAdReady = false;
    _isInterstitialAdReady = false;
    _isRewardedAdReady = false;
  }
}

/// Internal widget that holds a BannerAd and ensures the AdsService knows
/// when the main banner is attached to the widget tree. If `isMain` is true
/// we only toggle the in-use flag and do not dispose the ad on unmount. For
/// temporary ads (isMain=false) the widget would dispose the ad when removed.
class _BannerAdHolder extends StatefulWidget {
  final BannerAd ad;
  final bool isMain;

  const _BannerAdHolder({Key? key, required this.ad, this.isMain = false}) : super(key: key);

  @override
  State<_BannerAdHolder> createState() => _BannerAdHolderState();
}

class _BannerAdHolderState extends State<_BannerAdHolder> {
  @override
  void initState() {
    super.initState();
    if (widget.isMain) {
      AdsService._bannerAdInUse = true;
    }
  }

  @override
  void dispose() {
    if (widget.isMain) {
      AdsService._bannerAdInUse = false;
    } else {
      try {
        widget.ad.dispose();
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.ad.size.width.toDouble(),
      height: widget.ad.size.height.toDouble(),
      child: AdWidget(ad: widget.ad),
    );
  }
}
