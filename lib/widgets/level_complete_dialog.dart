import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/books_data.dart';
import '../data/stage_catalog.dart';
import '../models/stamp_item.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import 'coin_icon.dart';
import 'daily_summary_dialog.dart';
import 'postcard.dart';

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

  bool get _rewardedAdClaimed => widget.game.levelRewardAdClaimed;
  set _rewardedAdClaimed(bool v) => widget.game.levelRewardAdClaimed = v;
  bool _isTransitioning = false;
  bool _isClaimingReward = false;

  bool get _chestAdClaimed => widget.game.chestAdClaimed;
  set _chestAdClaimed(bool v) => widget.game.chestAdClaimed = v;
  bool _isClaimingChest = false;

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
    final prevProgress = ((currentStage - 1) / totalStages).clamp(0.0, 1.0);
    final targetProgress = (currentStage / totalStages).clamp(0.0, 1.0);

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

    // The victory handler sets the stamp / chapter chest after several
    // awaited storage writes, possibly after this dialog has built.
    // Rebuild when the provider changes so they still appear.
    widget.game.addListener(_onGameChanged);
  }

  void _onGameChanged() {
    // Once leaving, the provider is already loading the next board; don't
    // redraw the closing dialog with that level's data.
    if (mounted && !_isTransitioning) setState(() {});
  }

  @override
  void dispose() {
    widget.game.removeListener(_onGameChanged);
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

    // Daily Challenge: "RETURN TO MAP" goes Home (no replay loop).
    if (g.daily) {
      Navigator.of(context).pop('home');
      return;
    }
    final wasBoss = g.isBossLevelNow;

    // Paced interstitial ad check with resilient fallback
    AdService().showInterstitialIfEligible(
      context,
      stage: g.currentStage,
      level: g.currentLevel,
      onDismissed: () {
        if (!mounted) return;
        Navigator.of(context).pop('next');
        if (wasBoss) {
          g.nextStage();
        } else {
          g.nextLevel();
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

    final bonus = g.levelRewardCoins;
    final earned = await AdService().showRewardedAd(
      context,
      rewardDescription: 'Double Your Stage Coins (+$bonus)!',
      onRewardEarned: () {
        // Grant even if the dialog closed meanwhile: the player watched the ad.
        g.addCoins(bonus);
        if (mounted) setState(() => _rewardedAdClaimed = true);
      },
    );

    if (mounted) {
      setState(() {
        _isClaimingReward = false;
        if (earned) _rewardedAdClaimed = true;
      });
    }
  }

  void _onDoubleChestTapped() async {
    if (_isClaimingChest || _chestAdClaimed) return;
    _isClaimingChest = true;

    final g = widget.game;
    g.sound.playButtonTap();

    final chest = g.chapterChestCoins;
    final earned = await AdService().showRewardedAd(
      context,
      rewardDescription: 'Double Your Chapter Chest (+$chest)!',
      onRewardEarned: () {
        g.addCoins(chest);
        if (mounted) setState(() => _chestAdClaimed = true);
      },
    );

    if (mounted) {
      setState(() {
        _isClaimingChest = false;
        if (earned) _chestAdClaimed = true;
      });
    }
  }

  void _showDailySummary() {
    showDialog(
      context: context,
      builder: (_) => DailySummaryDialog(
        onDismiss: () {
          Navigator.of(context).pop('home');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final isDark = g.isDarkTheme;
    final StampItem? stamp = g.newlyUnlockedStamp;

    // Resolve stage data
    final stageInfo = stageInfoFor(g.currentStage);

    // System back must not close this dialog: GameScreen would just reopen
    // it (the board is still solved). Players leave via NEXT or HOME.
    return PopScope(
      canPop: false,
      child: Stack(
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
            child: SingleChildScrollView(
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
                          g.daily
                              ? 'DAILY COMPLETE'
                              : (g.isBossLevelNow ? 'STAGE CLEARED' : 'LEVEL CLEARED'),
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
                      width: 86,
                      height: 86,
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
                        g.daily ? '📅' : stageInfo.emoji,
                        style: const TextStyle(fontSize: 44),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Victory Title & Stage Name
                  Text(
                    g.daily
                        ? 'Daily Challenge'
                        : (g.isEndless
                            ? 'Endless · Level ${g.currentLevel}'
                            : (g.isBossLevelNow
                                ? 'Stage ${stageInfo.stageNumber}'
                                : 'Stage ${stageInfo.stageNumber} · Level ${g.currentLevel}/${stageInfo.levelsCount}')),
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    g.daily
                        ? 'Daily Puzzle Solved'
                        : (g.isEndless ? 'Mastery Mode' : stageInfo.displayName),
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: stageInfo.color,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Chapter Completion Chest: postcard reveal + bonus coins
                  if (stamp != null && g.chapterChestCoins > 0) ...[
                    Builder(builder: (context) {
                      final chapter = chapterForStageData(stamp.stageMilestone);
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: stamp.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: stamp.color, width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Chapter Complete',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: stamp.color,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Postcard(
                              bookNumber: chapter.chapterNumber,
                              title: chapter.title,
                              icon: chapter.icon,
                              color: chapter.color,
                              locked: false,
                              width: 150,
                              height: 100,
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFA000).withOpacity(0.18),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CoinIcon(size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Chapter Chest: +${g.chapterChestCoins} Coins',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (_chestAdClaimed)
                              Text(
                                '2x Chest Bonus Claimed',
                                style: GoogleFonts.fredoka(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF00C853),
                                ),
                              )
                            else if (AdService().isRewardedAdReady)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _isClaimingChest ? null : _onDoubleChestTapped,
                                  icon: const Icon(Icons.card_giftcard_rounded, color: Color(0xFFFFA000), size: 18),
                                  label: Text(
                                    _isClaimingChest
                                        ? 'LOADING VIDEO...'
                                        : '2X CHEST (+${g.chapterChestCoins}) • WATCH AD',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFFFA000),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFFFFA000), width: 2),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                  ] else if (stamp != null) ...[
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: stamp.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: stamp.color, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Icon(stamp.icon, size: 28, color: stamp.color),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'New Stamp Unlocked',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: stamp.color,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                Text(
                                  stamp.title,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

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
                                size: 42,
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

                  const SizedBox(height: 14),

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
                          const CoinIcon(size: 22),
                          const SizedBox(width: 8),
                          Text(
                            g.daily
                                ? (g.levelRewardCoins > 0 ? '+${g.levelRewardCoins} Daily Coins' : 'Daily reward already claimed')
                                : (g.isBossLevelNow
                                    ? '+${g.levelRewardCoins} Boss Coins (2.5x)'
                                    : '+${g.levelRewardCoins} Coins Earned'),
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

                  const SizedBox(height: 16),

                  // Stage Map Progress Bar (Sweeping Animation)
                  if (!g.daily) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                          const SizedBox(height: 6),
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
                    const SizedBox(height: 16),
                  ],

                  // Daily Challenge Share Card Trigger
                  if (g.daily) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showDailySummary,
                        icon: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                        label: Text(
                          'VIEW DAILY RESULT CARD',
                          style: GoogleFonts.fredoka(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 2X Coins Rewarded Ad Button
                  if (_rewardedAdClaimed) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C853).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF00C853).withOpacity(0.5)),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF00C853), size: 16),
                          const SizedBox(width: 6),
                          Text(
                            '2x Bonus Coins Claimed',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF00C853),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isClaimingReward ? null : _onDoubleCoinsTapped,
                        icon: const Icon(Icons.card_giftcard_rounded, color: Color(0xFFFFA000), size: 20),
                        label: Text(
                          _isClaimingReward ? 'LOADING VIDEO...' : '2X COINS (+${g.levelRewardCoins}) • WATCH AD',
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            g.daily
                                ? 'Return to Map'
                                : (g.isBossLevelNow
                                    ? (g.currentStage >= totalStages ? 'Enter Endless Mode' : 'Next Stage')
                                    : 'Next Level'),
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          if (!g.daily) ...[
                            const SizedBox(width: 6),
                            Icon(
                              g.isBossLevelNow && g.currentStage >= totalStages
                                  ? Icons.emoji_events_rounded
                                  : Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
    );
  }
}
