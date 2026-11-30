import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Comprehensive Ad Placement & Management Service.
/// Follows industry best practices for casual puzzle games:
/// 1. Interstitial Ads: Paced level-completion ads with strict cooldown & frequency capping.
/// 2. Rewarded Video Ads: High-value player-initiated rewards (Extra Coins, Free Hints, 2X Win).
/// 3. Banner Ads: Safe bottom-docked banner placements that never obstruct gameplay.
class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // Pacing & Frequency Capping
  DateTime? _lastInterstitialTime;
  int _completedLevelsSinceLastAd = 0;
  static const int _minLevelsBetweenInterstitials = 2; // Show at most every 2 completed levels
  static const int _interstitialCooldownSeconds = 45; // At least 45s between interstitials

  // Total Ad Stats
  int interstitialsShown = 0;
  int rewardedAdsWatched = 0;

  /// Check whether an interstitial ad is eligible to be shown right now.
  bool shouldShowInterstitial({required int currentLevel}) {
    // Grace period: No ads on first 2 levels for smooth onboarding
    if (currentLevel <= 2) return false;

    _completedLevelsSinceLastAd++;
    if (_completedLevelsSinceLastAd < _minLevelsBetweenInterstitials) {
      return false;
    }

    if (_lastInterstitialTime != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialTime!).inSeconds;
      if (elapsed < _interstitialCooldownSeconds) {
        return false;
      }
    }

    return true;
  }

  /// Show a paced interstitial ad on level transition.
  Future<void> showInterstitial(
    BuildContext context, {
    required VoidCallback onDismissed,
  }) async {
    _lastInterstitialTime = DateTime.now();
    _completedLevelsSinceLastAd = 0;
    interstitialsShown++;

    await showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.92),
      pageBuilder: (ctx, anim1, anim2) => _InterstitialAdModal(onDismiss: () {
        Navigator.of(ctx).pop();
        onDismissed();
      }),
    );
  }

  /// Show a Rewarded Video Ad with high player incentive.
  Future<bool> showRewardedAd(
    BuildContext context, {
    required String rewardDescription,
    required VoidCallback onRewardEarned,
  }) async {
    rewardedAdsWatched++;
    bool earned = false;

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
        onDismiss: () => Navigator.of(ctx).pop(),
      ),
    );

    return earned;
  }
}

// ── Realistic Paced Interstitial Ad Modal ──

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
            // Top Bar with Ad badge & Close button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.amber[700],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'ADVERTISEMENT',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  _countdown > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: Text(
                            'Skip in $_countdown',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: widget.onDismiss,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E88E5),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'CLOSE',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),

            const Spacer(),

            // Creative Ad Showcase Card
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
                border: Border.all(color: const Color(0xFF334155), width: 2),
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
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00C853), Color(0xFF007E33)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00C853).withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.stars_rounded, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Word Search Master',
                    style: GoogleFonts.fredoka(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '100+ Stages • Calming Background Music • Offline Play',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _countdown == 0 ? widget.onDismiss : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C853),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 6,
                    ),
                    child: Text(
                      _countdown > 0 ? 'Loading Next Stage...' : 'CONTINUE PLAYING',
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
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

// ── Rewarded Video Ad Modal ──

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
            widget.onRewardEarned();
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
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C853),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'REWARDED AD',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.0,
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
                              'COLLECT REWARD',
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

            // Card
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
