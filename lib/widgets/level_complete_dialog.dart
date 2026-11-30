import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';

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
  late AnimationController _starCtrl;
  late Animation<double> _scaleAnim;
  late List<Animation<double>> _starAnims;

  int _displayedCoins = 0;
  late int _targetCoins;

  @override
  void initState() {
    super.initState();

    _targetCoins = widget.game.daily ? 50 : 25;

    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));
    _confettiCtrl.play();

    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _scaleCtrl.forward();

    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _starAnims = List.generate(3, (i) {
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _starCtrl,
          curve: Interval(i * 0.25, 0.65 + i * 0.15, curve: Curves.elasticOut),
        ),
      );
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _starCtrl.forward();
    });

    // Animate coin counter
    _animateCoins();
  }

  void _animateCoins() {
    const steps = 20;
    for (int i = 1; i <= steps; i++) {
      Future.delayed(Duration(milliseconds: 600 + i * 30), () {
        if (mounted) {
          setState(() {
            _displayedCoins = (_targetCoins * i / steps).round();
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _scaleCtrl.dispose();
    _starCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stars = widget.game.starsEarned;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Confetti burst
        ConfettiWidget(
          confettiController: _confettiCtrl,
          blastDirectionality: BlastDirectionality.explosive,
          emissionFrequency: 0.07,
          numberOfParticles: 20,
          gravity: 0.3,
          shouldLoop: false,
          colors: const [
            Color(0xFFFFD166), Color(0xFFEF4444), Color(0xFF10B981),
            Color(0xFF3B82F6), Color(0xFF8B5CF6), Color(0xFFF97316),
          ],
        ),

        // Dialog Card
        ScaleTransition(
          scale: _scaleAnim,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.white, Color(0xFFF0F9FF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 4,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Emoji + Title
                  const Text('🎉', style: TextStyle(fontSize: 52)),
                  const SizedBox(height: 6),
                  Text(
                    widget.game.daily ? 'Daily Complete!' : 'Level Clear!',
                    style: GoogleFonts.fredoka(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E3A8A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getTimeMessage(widget.game.elapsedSeconds),
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Star Rating ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final filled = i < stars;
                      return ScaleTransition(
                        scale: _starAnims[i],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            filled ? '⭐' : '☆',
                            style: TextStyle(
                              fontSize: 40,
                              color: filled
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // ── Coins Earned ──
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFBBF24), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Coins Earned',
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                color: const Color(0xFF78350F),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '+$_displayedCoins',
                              style: GoogleFonts.fredoka(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFD97706),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Next Level Button ──
                  _PressableButton(
                    label: widget.game.daily ? '🏠  Home' : '▶  Next Level',
                    gradient: const [Color(0xFF3B82F6), Color(0xFF6366F1)],
                    onTap: () {
                      widget.game.sound.playButtonTap();
                      if (!widget.game.daily) {
                        widget.game.nextLevel();
                      }
                      Navigator.of(context).pop();
                    },
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Back to Menu',
                      style: GoogleFonts.nunito(
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getTimeMessage(int seconds) {
    if (seconds < 30) return '⚡ Lightning fast!';
    if (seconds < 60) return '🔥 Blazing speed!';
    if (seconds < 120) return '👏 Great work!';
    return '😊 Well done!';
  }
}

class _PressableButton extends StatefulWidget {
  final String label;
  final List<Color> gradient;
  final VoidCallback onTap;
  const _PressableButton({required this.label, required this.gradient, required this.onTap});

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      lowerBound: 0.94,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) {
        _ctrl.forward();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.forward(),
      child: ScaleTransition(
        scale: _ctrl,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: widget.gradient),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: widget.gradient.last.withOpacity(0.45),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.label,
              style: GoogleFonts.fredoka(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
