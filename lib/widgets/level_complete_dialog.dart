import 'dart:math';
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

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 4));
    _confettiCtrl.play();

    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _scaleCtrl.forward();

    // Stage Progress Animation (smooth sweep from prev to new)
    final g = widget.game;
    const stageTotal = 9;
    final currentInStage = ((g.level - 1) % stageTotal) + 1;
    final prevFraction = max(0.05, (currentInStage - 1) / stageTotal);
    final targetFraction = (currentInStage / stageTotal).clamp(0.05, 1.0);

    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnim = Tween<double>(begin: prevFraction, end: targetFraction).animate(
      CurvedAnimation(parent: _progressCtrl, curve: Curves.easeOutCubic),
    );

    _coinPopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _coinPopAnim = CurvedAnimation(parent: _coinPopCtrl, curve: Curves.bounceOut);

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _progressCtrl.forward();
        _coinPopCtrl.forward();
      }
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
    final g = widget.game;
    g.sound.playButtonTap();

    // Paced interstitial ad check
    final adService = AdService();
    if (adService.shouldShowInterstitial(currentLevel: g.level)) {
      adService.showInterstitial(
        context,
        onDismissed: () {
          g.nextLevel();
          Navigator.of(context).pop();
        },
      );
    } else {
      g.nextLevel();
      Navigator.of(context).pop();
    }
  }

  void _onDoubleCoinsTapped() {
    final g = widget.game;
    g.sound.playButtonTap();

    AdService().showRewardedAd(
      context,
      rewardDescription: 'Double Your Stage Coins (+30 🪙)!',
      onRewardEarned: () {
        setState(() {
          _rewardedAdClaimed = true;
          g.coins += 30;
          g.storage.setCoins(g.coins);
          g.sound.playWordFound();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;

    // Resolve category info or stage data
    final stageInfo = all100Stages.firstWhere(
      (s) => s.name.toLowerCase() == g.category.toLowerCase(),
      orElse: () => all100Stages.first,
    );

    const stageTotal = 9;
    final currentInStage = ((g.level - 1) % stageTotal) + 1;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Fireworks / Confetti particles
        Positioned(
          top: 100,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Color(0xFFE53935), // Red
              Color(0xFF43A047), // Green
              Color(0xFFFFB300), // Gold
              Color(0xFF1E88E5), // Blue
              Color(0xFFAB47BC), // Purple
            ],
            numberOfParticles: 40,
            emissionFrequency: 0.06,
            gravity: 0.15,
          ),
        ),

        // Main Two-Tone Dialog Card
        ScaleTransition(
          scale: _scaleAnim,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                // Two-Tone Card Container
                Container(
                  margin: const EdgeInsets.only(top: 45),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ── Golden-Amber Header Section ──
                        Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFFB300), // Amber Gold
                                Color(0xFFFFA000),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 52, 20, 18),
                          child: Column(
                            children: [
                              Text(
                                stageInfo.name,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.fredoka(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.25),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Stage Completed!',
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFFFF8E1),
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Coin Reward Pop Badge
                              ScaleTransition(
                                scale: _coinPopAnim,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.20),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🪙', style: TextStyle(fontSize: 18)),
                                      const SizedBox(width: 6),
                                      Text(
                                        '+15 Coins Earned',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ── Pure White Body Section ──
                        Container(
                          width: double.infinity,
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                          child: Column(
                            children: [
                              // Stage Progress Row (e.g. 2/9)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$currentInStage/$stageTotal',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1E293B),
                                    ),
                                  ),
                                  const Spacer(),
                                  _CoinMilestone(
                                    label: '4',
                                    isReached: currentInStage >= 4,
                                  ),
                                  const SizedBox(width: 28),
                                  _CoinMilestone(
                                    label: '9',
                                    isReached: currentInStage >= 9,
                                    isBig: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Animated Segmented Progress Track
                              AnimatedBuilder(
                                animation: _progressAnim,
                                builder: (ctx, _) {
                                  return Stack(
                                    children: [
                                      Container(
                                        height: 12,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE2E8F0),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        widthFactor: _progressAnim.value,
                                        child: Container(
                                          height: 12,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFF00E676), Color(0xFF00C853)],
                                            ),
                                            borderRadius: BorderRadius.circular(6),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF00C853).withOpacity(0.4),
                                                blurRadius: 6,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 24),

                              // Rewarded Video: 2X Coins Button
                              if (!_rewardedAdClaimed)
                                GestureDetector(
                                  onTap: _onDoubleCoinsTapped,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF8E1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: const Color(0xFFFFA000), width: 1.5),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('🎬', style: TextStyle(fontSize: 18)),
                                        const SizedBox(width: 8),
                                        Text(
                                          '2X COINS (+30 🪙)  •  WATCH AD',
                                          style: GoogleFonts.fredoka(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFFE65100),
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    '🎉 2X Coins Claimed (+30 🪙)',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2E7D32),
                                    ),
                                  ),
                                ),

                              // Big Emerald Green "NEXT" 3D Pill Button
                              _Pill3DButton(
                                text: 'NEXT',
                                color: const Color(0xFF00C853),
                                shadowColor: const Color(0xFF007E33),
                                onTap: _onNextTapped,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Floating Circular Stage Emblem on Top Border
                Positioned(
                  top: 0,
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: stageInfo.color,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      stageInfo.emoji,
                      style: const TextStyle(fontSize: 42),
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

class _CoinMilestone extends StatelessWidget {
  final String label;
  final bool isReached;
  final bool isBig;

  const _CoinMilestone({
    required this.label,
    required this.isReached,
    this.isBig = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isBig ? '💰' : '🪙',
          style: TextStyle(fontSize: isBig ? 24 : 18),
        ),
        const SizedBox(height: 2),
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isReached ? const Color(0xFF00C853) : const Color(0xFFCBD5E1),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill3DButton extends StatelessWidget {
  final String text;
  final Color color;
  final Color shadowColor;
  final VoidCallback onTap;

  const _Pill3DButton({
    required this.text,
    required this.color,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: GoogleFonts.fredoka(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
