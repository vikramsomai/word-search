import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// ============================================================================
// PRODUCTION ADMOB CONFIGURATION:
// Before building for Google Play release:
// 1. In android/app/src/main/AndroidManifest.xml, replace APPLICATION_ID with:
//    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID"
//               android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX"/>
// 2. Replace the test IDs below with your production AdMob Ad Unit IDs from:
//    https://admob.google.com
// ============================================================================

/// Enterprise-grade Ad Placement & Lifecycle Service.
/// Hardened for production with:
/// - Safe null guards & double-tap protection.
/// - Graceful offline & no-fill fallback modals.
/// - Strict frequency capping & level-completion pacing.
class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // Official Google AdMob Test Ad Unit IDs for Android
  static const String testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String testRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  // Live Ad Instances & Load Flags
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isAdMobInitialized = false;
  bool _isLoadingInterstitial = false;
  bool _isLoadingRewarded = false;
  bool _isShowingAd = false; // Prevents double-taps / overlapping modals

  // Pacing & Frequency Capping
  DateTime? _lastInterstitialTime;
  int _completedLevelsSinceLastAd = 0;
  static const int minLevelsBetweenInterstitials = 2; // At most every 2 completed stages
  static const int interstitialCooldownSeconds = 45; // At least 45s between interstitials

  // Stats
  int interstitialsShown = 0;
  int rewardedAdsWatched = 0;

  /// Check whether a rewarded ad is currently pre-loaded and ready.
  bool get isRewardedAdReady => _rewardedAd != null;

  /// Initialize MobileAds SDK and start preloading test ads.
  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      _isAdMobInitialized = true;
      debugPrint('[AdService] Google Mobile Ads initialized successfully with Test IDs.');
      _loadInterstitialAd();
      _loadRewardedAd();
    } catch (e) {
      debugPrint('[AdService] MobileAds initialize skipped/offline: $e');
    }
  }

  // ── Pre-loading Mechanics ──

  void _loadInterstitialAd() {
    if (!_isAdMobInitialized || _isLoadingInterstitial || _interstitialAd != null) return;
    _isLoadingInterstitial = true;

    try {
      InterstitialAd.load(
        adUnitId: testInterstitialId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _isLoadingInterstitial = false;
            debugPrint('[AdService] Interstitial Ad loaded successfully.');
          },
          onAdFailedToLoad: (error) {
            _interstitialAd = null;
            _isLoadingInterstitial = false;
            debugPrint('[AdService] Interstitial Ad failed to load: ${error.message}');
          },
        ),
      );
    } catch (e) {
      _isLoadingInterstitial = false;
      debugPrint('[AdService] Error loading Interstitial: $e');
    }
  }

  void _loadRewardedAd() {
    if (!_isAdMobInitialized || _isLoadingRewarded || _rewardedAd != null) return;
    _isLoadingRewarded = true;

    try {
      RewardedAd.load(
        adUnitId: testRewardedId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewardedAd = ad;
            _isLoadingRewarded = false;
            debugPrint('[AdService] Rewarded Ad loaded successfully.');
          },
          onAdFailedToLoad: (error) {
            _rewardedAd = null;
            _isLoadingRewarded = false;
            debugPrint('[AdService] Rewarded Ad failed to load: ${error.message}');
          },
        ),
      );
    } catch (e) {
      _isLoadingRewarded = false;
      debugPrint('[AdService] Error loading Rewarded Ad: $e');
    }
  }

  /// Check whether an interstitial ad is eligible to be shown right now.
  bool shouldShowInterstitial({required int currentLevel}) {
    // Grace period: Zero ads on first 2 levels for frictionless onboarding
    if (currentLevel <= 2) return false;

    _completedLevelsSinceLastAd++;
    if (_completedLevelsSinceLastAd < minLevelsBetweenInterstitials) {
      return false;
    }

    if (_lastInterstitialTime != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialTime!).inSeconds;
      if (elapsed < interstitialCooldownSeconds) {
        return false;
      }
    }

    return true;
  }

  /// Safely shows an interstitial ad if eligible according to pacing rules.
  /// Always invokes [onDismissed] even if the ad fails to load or the device is offline.
  Future<void> showInterstitialIfEligible(
    BuildContext context, {
    required int currentLevel,
    required VoidCallback onDismissed,
  }) async {
    if (!shouldShowInterstitial(currentLevel: currentLevel)) {
      onDismissed();
      return;
    }

    await showInterstitial(context, onDismissed: onDismissed);
  }

  /// Show a paced interstitial ad on level transition.
  Future<void> showInterstitial(
    BuildContext context, {
    required VoidCallback onDismissed,
  }) async {
    if (_isShowingAd) {
      onDismissed();
      return;
    }

    _isShowingAd = true;
    _lastInterstitialTime = DateTime.now();
    _completedLevelsSinceLastAd = 0;
    interstitialsShown++;

    // 1. Try displaying preloaded Google AdMob Interstitial
    if (_interstitialAd != null) {
      final ad = _interstitialAd!;
      _interstitialAd = null;

      final completer = Completer<void>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _isShowingAd = false;
          _loadInterstitialAd();
          if (!completer.isCompleted) completer.complete();
          onDismissed();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _isShowingAd = false;
          _loadInterstitialAd();
          if (!completer.isCompleted) completer.complete();
          onDismissed();
        },
      );

      try {
        await ad.show();
        return completer.future;
      } catch (e) {
        debugPrint('[AdService] AdMob show failed: $e');
        _isShowingAd = false;
        _loadInterstitialAd();
        onDismissed();
        return;
      }
    }

    // 2. Fallback to interactive test modal if not yet filled or offline
    _loadInterstitialAd();
    if (!context.mounted) {
      _isShowingAd = false;
      onDismissed();
      return;
    }

    try {
      await showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.92),
        pageBuilder: (ctx, anim1, anim2) => _InterstitialAdModal(
          onDismiss: () {
            if (ctx.mounted) Navigator.of(ctx).pop();
            _isShowingAd = false;
            onDismissed();
          },
        ),
      );
    } catch (e) {
      _isShowingAd = false;
      onDismissed();
    }
  }

  /// Show a Rewarded Video Ad with high player incentive.
  Future<bool> showRewardedAd(
    BuildContext context, {
    required String rewardDescription,
    required VoidCallback onRewardEarned,
  }) async {
    if (_isShowingAd) return false;
    _isShowingAd = true;
    rewardedAdsWatched++;
    bool earned = false;

    // 1. Try displaying preloaded Google AdMob Rewarded Ad
    if (_rewardedAd != null) {
      final ad = _rewardedAd!;
      _rewardedAd = null;

      final completer = Completer<bool>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _isShowingAd = false;
          _loadRewardedAd();
          if (!completer.isCompleted) completer.complete(earned);
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _isShowingAd = false;
          _loadRewardedAd();
          if (!completer.isCompleted) completer.complete(earned);
        },
      );

      try {
        await ad.show(
          onUserEarnedReward: (ad, reward) {
            earned = true;
            onRewardEarned();
          },
        );
        return completer.future;
      } catch (e) {
        debugPrint('[AdService] Rewarded ad show failed: $e');
        _isShowingAd = false;
        _loadRewardedAd();
      }
    }

    // 2. Fallback modal if ad is not yet filled or offline
    _loadRewardedAd();
    if (!context.mounted) {
      _isShowingAd = false;
      return false;
    }

    try {
      await showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.94),
        pageBuilder: (ctx, anim1, anim2) => _RewardedAdModal(
          rewardDescription: rewardDescription,
          onRewardEarned: () {
            earned = true;
            onRewardEarned();
          },
          onDismiss: () {
            if (ctx.mounted) Navigator.of(ctx).pop();
            _isShowingAd = false;
          },
        ),
      );
    } catch (e) {
      _isShowingAd = false;
    }

    _isShowingAd = false;
    return earned;
  }

  /// Create a Banner Ad instance configured with the official test ID.
  BannerAd createBannerAd({
    required void Function(Ad) onAdLoaded,
    required void Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: testBannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }
}

// ── Realistic Paced Interstitial Ad Modal (Fallback & Visual Preview) ──

class _InterstitialAdModal extends StatefulWidget {
  final VoidCallback onDismiss;
  const _InterstitialAdModal({required this.onDismiss});

  @override
  State<_InterstitialAdModal> createState() => _InterstitialAdModalState();
}

class _InterstitialAdModalState extends State<_InterstitialAdModal> {
  int _countdown = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() {
          if (_countdown > 0) {
            _countdown--;
          } else {
            _timer?.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'ADMOB TEST AD',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  if (_countdown == 0)
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                      onPressed: widget.onDismiss,
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Skip in ${_countdown}s',
                        style: GoogleFonts.fredoka(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const Spacer(),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.25),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: const Text('🎮', style: TextStyle(fontSize: 40)),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Google AdMob Test Interstitial',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Test Ad Unit ID: ${AdService.testInterstitialId}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_countdown == 0)
                    ElevatedButton(
                      onPressed: widget.onDismiss,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'CONTINUE TO NEXT STAGE',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ── Realistic Rewarded Video Ad Modal (Fallback & Visual Preview) ──

class _RewardedAdModal extends StatefulWidget {
  final String rewardDescription;
  final VoidCallback onRewardEarned;
  final VoidCallback onDismiss;

  const _RewardedAdModal({
    required this.rewardDescription,
    required this.onRewardEarned,
    required this.onDismiss,
  });

  @override
  State<_RewardedAdModal> createState() => _RewardedAdModalState();
}

class _RewardedAdModalState extends State<_RewardedAdModal> {
  int _secondsLeft = 5;
  Timer? _timer;
  bool _rewardGranted = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() {
          if (_secondsLeft > 1) {
            _secondsLeft--;
          } else {
            _secondsLeft = 0;
            _rewardGranted = true;
            _timer?.cancel();
            widget.onRewardEarned();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'ADMOB REWARDED AD',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (_rewardGranted)
                    GestureDetector(
                      onTap: widget.onDismiss,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C853),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Claim Reward',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Reward in ${_secondsLeft}s',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const Spacer(),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: _rewardGranted ? const Color(0xFF00C853) : const Color(0xFFFFA000),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _rewardGranted ? '🎉 REWARD UNLOCKED!' : '🎁 WATCHING SPONSOR',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _rewardGranted ? const Color(0xFF00C853) : const Color(0xFFFFA000),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFA000).withOpacity(0.15),
                    ),
                    alignment: Alignment.center,
                    child: const Text('🪙', style: TextStyle(fontSize: 40)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.rewardDescription,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Test Ad Unit ID: ${AdService.testRewardedId}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_rewardGranted)
                    ElevatedButton(
                      onPressed: widget.onDismiss,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 6,
                      ),
                      child: Text(
                        'CLAIM REWARD',
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    LinearProgressIndicator(
                      value: (5 - _secondsLeft) / 5.0,
                      backgroundColor: Colors.white12,
                      color: const Color(0xFFFFA000),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                ],
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}
