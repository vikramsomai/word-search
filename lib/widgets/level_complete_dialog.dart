import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/stages_data.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';

class LevelCompleteDialog extends StatefulWidget {
  final GameProvider game;
  const LevelCompleteDialog({super.key, required this.game});

  @override
  State<LevelCompleteDialog> createState() => _LevelCompleteDialogState();
}

class _LevelCompleteDialogState extends State<LevelCompleteDialog>
    with TickerProviderStateMixin {
  late ConfettiController _confettiCtrl;
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  late AnimationController _progressCtrl;
  late Animation<double> _progressAnim;

  late AnimationController _coinPopCtrl;
  late Animation<double> _coinPopAnim;

  bool _rewardedAdClaimed = false;
  bool _isTransitioning = false;
  bool _isClaimingReward = false;

  @override
  void initState() {
    super.initState();

    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    _confettiCtrl.play();

    // Stage Emblem Elastic Entrance
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = CurvedAnimation(
      parent: _scaleCtrl,
      curve: Curves.elasticOut,
    );
    _scaleCtrl.forward();

    // Progress Bar Sweep
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    final currentStage = widget.game.currentStage;
    final prevProgress = ((currentStage - 1) / 100.0).clamp(0.0, 1.0);
    final targetProgress = (currentStage / 100.0).clamp(0.0, 1.0);

    _progressAnim = Tween<double>(
      begin: prevProgress,
      end: targetProgress,
    ).animate(CurvedAnimation(parent: _progressCtrl, curve: Curves.easeOutCubic));

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _progressCtrl.forward();
    });

    // Coin Pop Badge Animation
    _coinPopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _coinPopAnim = CurvedAnimation(
      parent: _coinPopCtrl,
      curve: Curves.easeOutBack,
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _coinPopCtrl.forward();
    });

    widget.game.sound.playLevelWin();
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _scaleCtrl.dispose();
    _progressCtrl.dispose();
    _coinPopCtrl.dispose();
    super.dispose();
  }

  void _onNextTapped() {
    if (_isTransitioning) return;
    _isTransitioning = true;

    final g = widget.game;
    g.sound.playButtonTap();

    // Paced interstitial ad check with resilient fallback
    AdService().showInterstitialIfEligible(
      context,
      currentLevel: g.currentStage,
      onDismissed: () {
        if (!mounted) return;
        if (g.currentStage < 100) {
          g.nextStage();
          Navigator.of(context).pop('next');
        } else {
          Navigator.of(context).pop('home');
        }
      },
    );
  }

  void _onHomeTapped() {
    if (_isTransitioning) return;
    _isTransitioning = true;
    widget.game.sound.playButtonTap();
    Navigator.of(context).pop('home');
  }

  void _onDoubleCoinsTapped() async {
    if (_isClaimingReward || _rewardedAdClaimed) return;
    _isClaimingReward = true;

    final g = widget.game;
    g.sound.playButtonTap();

    final earned = await AdService().showRewardedAd(
      context,
      rewardDescription: 'Double Your Stage Coins (+30 🪙)!',
      onRewardEarned: () {
        if (mounted) {
          setState(() {
            _rewardedAdClaimed = true;
            g.addCoins(30);
          });
        }
      },
    );

    if (mounted) {
      setState(() {
        _isClaimingReward = false;
        if (earned) _rewardedAdClaimed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final isDark = g.isDarkTheme;

    // Resolve stage data
    final stageInfo = all100Stages[(g.currentStage - 1).clamp(0, all100Stages.length - 1)];

    return Stack(
      alignment: Alignment.center,
      children: [
        // Confetti Fireworks
        ConfettiWidget(
          confettiController: _confettiCtrl,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [
            Color(0xFFFFD700),
            Color(0xFF00E676),
            Color(0xFF00B0FF),
            Color(0xFFFF4081),
            Color(0xFFFF9100),
          ],
        ),

        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.5 : 0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top bar with Home Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.map_rounded,
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        size: 26,
                      ),
                      tooltip: 'Stage Map',
                      onPressed: _onHomeTapped,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C853).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'STAGE CLEARED',
                        style: GoogleFonts.fredoka(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF00C853),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balancing spacer
                  ],
                ),

                const SizedBox(height: 8),

                // Elastic Stage Emblem
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [stageInfo.color, stageInfo.color.withOpacity(0.75)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: stageInfo.color.withOpacity(0.4),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      stageInfo.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Victory Title & Stage Name
                Text(
                  'Stage ${stageInfo.stageNumber}',
                  style: GoogleFonts.fredoka(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  stageInfo.name,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: stageInfo.color,
                  ),
                ),

                const SizedBox(height: 14),

                // Staggered Star Pop
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final isEarned = i < g.starsEarned;
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: isEarned ? 1.0 : 0.4),
                      duration: Duration(milliseconds: 400 + i * 200),
                      curve: Curves.elasticOut,
                      builder: (ctx, val, child) {
                        return Transform.scale(
                          scale: val,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              Icons.star_rounded,
                              size: 44,
                              color: isEarned
                                  ? const Color(0xFFFFB300)
                                  : (isDark ? Colors.white24 : Colors.black12),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),

                const SizedBox(height: 16),

                // Floating Coin Pop Badge
                ScaleTransition(
                  scale: _coinPopAnim,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFA000).withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFFA000), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          '+25 Coins Earned',
                          style: GoogleFonts.fredoka(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Stage Map Progress Bar (Sweeping Animation)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Adventure Progress',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _progressAnim,
                            builder: (context, _) => Text(
                              '${(_progressAnim.value * 100).toInt()}%',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E88E5),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedBuilder(
                        animation: _progressAnim,
                        builder: (context, _) => ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: _progressAnim.value,
                            backgroundColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                            color: const Color(0xFF1E88E5),
                            minHeight: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 2X Coins Rewarded Ad Button
                if (!_rewardedAdClaimed) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isClaimingReward ? null : _onDoubleCoinsTapped,
                      icon: const Text('🎁', style: TextStyle(fontSize: 18)),
                      label: Text(
                        _isClaimingReward ? 'LOADING VIDEO...' : '2X COINS (+30 🪙) • WATCH AD',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFFA000),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFFA000), width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Next Stage Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isTransitioning ? null : _onNextTapped,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C853),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 6,
                    ),
                    child: Text(
                      g.currentStage < 100 ? 'NEXT STAGE ➔' : 'FINISH ADVENTURE 🏆',
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
