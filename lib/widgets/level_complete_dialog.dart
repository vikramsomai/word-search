import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/categories.dart';
import '../providers/game_provider.dart';

class LevelCompleteDialog extends StatefulWidget {
  final GameProvider game;
  const LevelCompleteDialog({super.key, required this.game});

  @override
  State<LevelCompleteDialog> createState() => _LevelCompleteDialogState();
}

class _LevelCompleteDialogState extends State<LevelCompleteDialog>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiCtrl;
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 4));
    _confettiCtrl.play();

    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _scaleCtrl.forward();

    widget.game.sound.playLevelWin();
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final catInfo = appCategories.firstWhere(
      (c) => c.name == g.category,
      orElse: () => appCategories.first,
    );

    // Calculate stage level progress (e.g. 2/9 in current stage)
    const stageTotal = 9;
    final currentInStage = ((g.level - 1) % stageTotal) + 1;
    final progressFraction = currentInStage / stageTotal;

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
            numberOfParticles: 35,
            emissionFrequency: 0.05,
            gravity: 0.15,
          ),
        ),

        // Main Two-Tone Dialog Card
        ScaleTransition(
          scale: _scaleAnim,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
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
                        // ── Golden Header Section ──
                        Container(
                          width: double.infinity,
                          color: const Color(0xFFFFCA28),
                          padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
                          child: Column(
                            children: [
                              Text(
                                'Level ${g.level} Cleared!',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.fredoka(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF78350F), // Bronze dark amber
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Mint Pill: Bonus coins badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2F1),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  g.daily ? 'Daily Reward: +50 🪙' : 'Reward: +25 🪙',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF00695C),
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
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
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
                                  // Milestone 4 coin stack icon
                                  _CoinMilestone(
                                    label: '4',
                                    isReached: currentInStage >= 4,
                                  ),
                                  const SizedBox(width: 32),
                                  // Milestone 9 big coin stack icon
                                  _CoinMilestone(
                                    label: '9',
                                    isReached: currentInStage >= 9,
                                    isBig: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Segmented Progress Track
                              Stack(
                                children: [
                                  Container(
                                    height: 10,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2E8F0),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: progressFraction.clamp(0.05, 1.0),
                                    child: Container(
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00C853),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),

                              // Big Emerald Green "NEXT" 3D Pill Button
                              _Pill3DButton(
                                text: 'NEXT',
                                color: const Color(0xFF00C853),
                                shadowColor: const Color(0xFF007E33),
                                onTap: () {
                                  g.sound.playButtonTap();
                                  g.nextLevel();
                                  Navigator.of(context).pop();
                                },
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
                      color: catInfo.primaryColor,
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
                      catInfo.emoji,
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
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: GoogleFonts.fredoka(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
