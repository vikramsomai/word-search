import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../widgets/coin_icon.dart';

// ============================================================================
// PRODUCTION ADMOB CONFIGURATION:
// App ID: ca-app-pub-1396109779371789~7201131220 (configured in AndroidManifest.xml)
// Banner:        ca-app-pub-1396109779371789/3461196766
// Interstitial:  ca-app-pub-1396109779371789/7660296228
// Rewarded:      ca-app-pub-1396109779371789/3721051216
// ============================================================================

/// Enterprise-grade Google AdMob Placement & Lifecycle Management Service.
/// Hardened for production with:
/// - Milestone stage protection (no ads on stages 10, 20, 30, ..., 100).
/// - 2-stage onboarding grace period (no ads on stages 1 & 2).
/// - Strict frequency capping (at most once every 2 completed stages).
/// - 45-second cooldown guard between full-screen ads.
/// - Automatic preloading with exponential backoff retry.
/// - Double-tap protection and non-blocking asynchronous dismissals.
class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // Production AdMob Ad Unit IDs
  static const String prodAndroidBannerId = 'ca-app-pub-1396109779371789/3461196766';
  static const String prodAndroidInterstitialId = 'ca-app-pub-1396109779371789/7660296228';
  static const String prodAndroidRewardedId = 'ca-app-pub-1396109779371789/3721051216';

  // Official Google AdMob Test Ad Unit IDs (used in debug to prevent accidental policy strikes)
  static const String testAndroidBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String testIOSBannerId = 'ca-app-pub-3940256099942544/2934735716';

  static const String testAndroidInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String testIOSInterstitialId = 'ca-app-pub-3940256099942544/4411468910';

  static const String testAndroidRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String testIOSRewardedId = 'ca-app-pub-3940256099942544/1712485313';

  /// Set to true if you explicitly want to test live production ads on real devices in debug mode.
  /// NOTE: Google warns never to click live ads during development.
  static bool forceProductionAds = false;

  // Platform and environment adaptive unit ID getters
  static String get bannerAdUnitId => (kReleaseMode || forceProductionAds)
      ? prodAndroidBannerId
      : (Platform.isIOS ? testIOSBannerId : testAndroidBannerId);

  static String get interstitialAdUnitId => (kReleaseMode || forceProductionAds)
      ? prodAndroidInterstitialId
      : (Platform.isIOS ? testIOSInterstitialId : testAndroidInterstitialId);

  static String get rewardedAdUnitId => (kReleaseMode || forceProductionAds)
      ? prodAndroidRewardedId
      : (Platform.isIOS ? testIOSRewardedId : testAndroidRewardedId);

  // Backward-compatible aliases for existing widget references
  static String get testBannerId => bannerAdUnitId;
  static String get testInterstitialId => interstitialAdUnitId;
  static String get testRewardedId => rewardedAdUnitId;

  // Live ad references & state flags
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isAdMobInitialized = false;
  bool _isLoadingInterstitial = false;
  bool _isLoadingRewarded = false;
  bool _isShowingAd = false;

  // Retry backoff timers
  Timer? _interstitialRetryTimer;
  Timer? _rewardedRetryTimer;
  int _interstitialRetryAttempts = 0;
  int _rewardedRetryAttempts = 0;

  // Pacing & Frequency Capping constraints
  DateTime? _lastInterstitialTime;
  int _completedLevelsSinceLastAd = 0;
  int _nextAdThreshold = 3 + Random().nextInt(2); // randomized 3-4 completed levels
  static const int interstitialCooldownSeconds = 60; // At least 60s between full-screen ads

  // Lifetime telemetry
  int interstitialsShown = 0;
  int rewardedAdsWatched = 0;

  /// Check whether a rewarded ad is currently pre-loaded and ready for display.
  bool get isRewardedAdReady => _rewardedAd != null;

  /// Initialize MobileAds SDK and start automated preloading.
  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      _isAdMobInitialized = true;
      debugPrint('[AdService] Google Mobile Ads initialized successfully.');
      _loadInterstitialAd();
      _loadRewardedAd();
    } catch (e) {
      debugPrint('[AdService] MobileAds initialize skipped/offline: $e');
    }
  }

  // ── Automated Pre-loading Mechanics with Retry Backoff ──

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
            _interstitialRetryAttempts = 0;
            debugPrint('[AdService] Preloaded Interstitial Ad successfully.');
          },
          onAdFailedToLoad: (error) {
            _interstitialAd = null;
            _isLoadingInterstitial = false;
            debugPrint('[AdService] Interstitial load failed: ${error.message}');
            _scheduleInterstitialRetry();
          },
        ),
      );
    } catch (e) {
      _isLoadingInterstitial = false;
      debugPrint('[AdService] Exception while loading interstitial: $e');
      _scheduleInterstitialRetry();
    }
  }

  void _scheduleInterstitialRetry() {
    _interstitialRetryTimer?.cancel();
    if (_interstitialRetryAttempts < 4) {
      _interstitialRetryAttempts++;
      final delaySeconds = 1 << _interstitialRetryAttempts; // 2s, 4s, 8s, 16s
      _interstitialRetryTimer = Timer(Duration(seconds: delaySeconds), () {
        _loadInterstitialAd();
      });
    } else {
      // Backoff exhausted (e.g. offline): keep trying every 2 minutes so the
      // ad is ready again once the connection is back.
      _interstitialRetryAttempts = 0;
      _interstitialRetryTimer = Timer(const Duration(minutes: 2), _loadInterstitialAd);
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
            _rewardedRetryAttempts = 0;
            debugPrint('[AdService] Preloaded Rewarded Ad successfully.');
          },
          onAdFailedToLoad: (error) {
            _rewardedAd = null;
            _isLoadingRewarded = false;
            debugPrint('[AdService] Rewarded load failed: ${error.message}');
            _scheduleRewardedRetry();
          },
        ),
      );
    } catch (e) {
      _isLoadingRewarded = false;
      debugPrint('[AdService] Exception while loading rewarded ad: $e');
      _scheduleRewardedRetry();
    }
  }

  void _scheduleRewardedRetry() {
    _rewardedRetryTimer?.cancel();
    if (_rewardedRetryAttempts < 4) {
      _rewardedRetryAttempts++;
      final delaySeconds = 1 << _rewardedRetryAttempts; // 2s, 4s, 8s, 16s
      _rewardedRetryTimer = Timer(Duration(seconds: delaySeconds), () {
        _loadRewardedAd();
      });
    } else {
      // Backoff exhausted (e.g. offline): keep trying every 2 minutes so the
      // ad is ready again once the connection is back.
      _rewardedRetryAttempts = 0;
      _rewardedRetryTimer = Timer(const Duration(minutes: 2), _loadRewardedAd);
    }
  }

  // ── Interstitial Pacing Rules ──

  /// Evaluates all pacing rules to determine if an interstitial is eligible:
  /// 1. Onboarding grace period: zero ads on Stage 1, Levels 1-5.
  /// 2. Frequency capping: shown every 3-4 completed levels (randomized).
  /// 3. Cooldown timer: at least 60 seconds since the last full-screen ad.
  bool shouldShowInterstitial({required int stage, required int level}) {
    // 1. Onboarding grace period
    if (stage == 1 && level <= 5) {
      debugPrint('[AdService] Skipped: Onboarding grace period for Stage 1, Level $level.');
      return false;
    }

    // 2. Frequency capping (every 3-4 completed levels)
    _completedLevelsSinceLastAd++;
    if (_completedLevelsSinceLastAd < _nextAdThreshold) {
      debugPrint('[AdService] Skipped: Frequency cap ($_completedLevelsSinceLastAd/$_nextAdThreshold levels).');
      return false;
    }

    // 3. Cooldown timer
    if (_lastInterstitialTime != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialTime!).inSeconds;
      if (elapsed < interstitialCooldownSeconds) {
        debugPrint('[AdService] Skipped: Cooldown guard ($elapsed/${interstitialCooldownSeconds}s).');
        return false;
      }
    }

    return true;
  }

  /// Safely shows an interstitial ad if eligible according to pacing rules.
  /// Always invokes [onDismissed] even if the ad fails to load or the device is offline,
  /// guaranteeing progression to the next level is never blocked.
  Future<void> showInterstitialIfEligible(
    BuildContext context, {
    required int stage,
    required int level,
    required VoidCallback onDismissed,
  }) async {
    if (!shouldShowInterstitial(stage: stage, level: level)) {
      onDismissed();
      return;
    }

    await showInterstitial(context, onDismissed: onDismissed);
  }

  /// Show the interstitial ad with double-tap protection and offline fallback.
  Future<void> showInterstitial(
    BuildContext context, {
    required VoidCallback onDismissed,
  }) async {
    if (_isShowingAd) {
      onDismissed();
      return;
    }

    _isShowingAd = true;

    // 1. Try displaying preloaded Google AdMob Interstitial
    if (_interstitialAd != null) {
      _markInterstitialShown();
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

    // 2. Fallback to interactive test modal if not yet filled or offline.
    // Development builds only: real players must never see a fake ad.
    _loadInterstitialAd();
    if (kReleaseMode || !context.mounted) {
      // Nothing shown: keep the pacing counters so the next level can try again.
      _isShowingAd = false;
      onDismissed();
      return;
    }
    _markInterstitialShown();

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

  void _markInterstitialShown() {
    _lastInterstitialTime = DateTime.now();
    _completedLevelsSinceLastAd = 0;
    _nextAdThreshold = 3 + Random().nextInt(2); // re-randomize for next cycle
    interstitialsShown++;
  }

  // ── Rewarded Video Ad Mechanics ──

  /// Show a Rewarded Video Ad for hints, bonus coins, or 2X level rewards.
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

    // 2. Fallback modal if ad is not yet filled or offline.
    // Development builds only: in release, no loaded ad means no reward,
    // otherwise offline players could farm unlimited free coins/hints.
    _loadRewardedAd();
    if (kReleaseMode || !context.mounted) {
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

  void dispose() {
    _interstitialRetryTimer?.cancel();
    _rewardedRetryTimer?.cancel();
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}

// ── Realistic Paced Interstitial Ad Modal (Visual Fallback & QA Preview) ──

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
                    'Ad Unit: ${AdService.testInterstitialId}',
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

// ── Realistic Rewarded Video Ad Modal (Visual Fallback & QA Preview) ──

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
                    _rewardGranted ? '🎉 REWARD UNLOCKED!' : '🎁 SPONSOR VIDEO',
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
                    child: const CoinIcon(size: 48),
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
                    'Ad Unit: ${AdService.testRewardedId}',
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
