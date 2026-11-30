import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../widgets/extra_words_dialog.dart';
import '../widgets/level_complete_dialog.dart';
import '../widgets/pause_dialog.dart';
import '../widgets/word_grid.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<GameProvider>().sound.startBgm();
      }
    });
  }

  @override
  void dispose() {
    SoundService().stopBgm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameProvider>();

    // Seamless Stage Victory Handling
    if (g.allFound && !_dialogShown) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (_) => LevelCompleteDialog(game: g),
        ).then((action) {
          if (!mounted) return;
          _dialogShown = false;
          if (action == 'home' || g.currentStage > 100) {
            Navigator.of(context).pop();
          } else {
            // Stay directly in GameScreen for stages 1 to 99!
            // Next stage is loaded in GameProvider.
            setState(() {});
          }
        });
      });
    }

    return Scaffold(
      body: MidnightBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // ── Header Bar matching top casual mobile puzzle games ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // Pause Button (Round Blue)
                    _RoundActionBtn(
                      icon: Icons.pause_rounded,
                      color: const Color(0xFF1E88E5),
                      iconColor: Colors.white,
                      onTap: () {
                        g.sound.playButtonTap();
                        PauseDialog.show(
                          context,
                          title: 'Pause',
                          onRestart: () {
                            Navigator.of(context).pop();
                            g.loadStage(g.currentStage);
                          },
                          onExit: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
                    const SizedBox(width: 12),

                    // Stage Name & Stage Number
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            g.category,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: g.isDarkTheme ? Colors.white : const Color(0xFF0F172A),
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            g.daily ? 'Daily Challenge' : 'Stage ${g.currentStage}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: g.isDarkTheme ? const Color(0xFF90CAF9) : const Color(0xFF1E88E5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Extra Word Book Icon (Opens clean ExtraWordsDialog - NO AD)
                    _RoundActionBtn(
                      icon: Icons.menu_book_rounded,
                      color: const Color(0xFFFFA000),
                      iconColor: Colors.white,
                      tooltip: 'Extra Words',
                      onTap: () {
                        g.sound.playButtonTap();
                        showDialog(
                          context: context,
                          builder: (_) => ExtraWordsDialog(game: g),
                        );
                      },
                    ),
                    const SizedBox(width: 8),

                    // Hint Button (Round Orange with Free Hint Ad Option)
                    _HintRoundBtn(
                      hints: g.hints,
                      coins: g.coins,
                      onTap: () {
                        if (g.hints <= 0 && g.coins < 10) {
                          g.sound.playButtonTap();
                          AdService().showRewardedAd(
                            context,
                            rewardDescription: 'Free Hint: Reveal Letter 💡!',
                            onRewardEarned: () {
                              g.hints += 1;
                              g.storage.setHints(g.hints);
                              g.hint();
                            },
                          );
                        } else {
                          g.hint();
                        }
                      },
                    ),
                    const SizedBox(width: 8),

                    // Restart Button (Round Orange ⟳)
                    _RoundActionBtn(
                      icon: Icons.refresh_rounded,
                      color: const Color(0xFFFF6D00),
                      iconColor: Colors.white,
                      tooltip: 'Restart Stage',
                      onTap: () {
                        g.sound.playButtonTap();
                        g.loadStage(g.currentStage);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              // ── Responsive 2-Column Word Bank Display ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: _buildWordBankGrid(g),
              ),

              const SizedBox(height: 8),

              // ── Main Game Board with Keyed Stage Refresh ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Center(
                    child: WordGrid(
                      key: ValueKey('grid_stage_${g.currentStage}_${g.puzzle?.grid.length}'),
                      game: g,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWordBankGrid(GameProvider g) {
    final words = g.puzzle?.words ?? [];
    if (words.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final colWidth = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: words.map((w) {
            final isFound = g.foundWords.contains(w.word);
            final wordColor = g.getColorForWord(w.word);

            return SizedBox(
              width: colWidth,
              child: _WordBankChip(
                word: w.word,
                isFound: isFound,
                wordColor: wordColor,
                isDark: g.isDarkTheme,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// Circular Action Button
class _RoundActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;
  final String? tooltip;

  const _RoundActionBtn({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final btn = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: iconColor, size: 24),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}

/// Circular Hint Button with badge & ad option
class _HintRoundBtn extends StatelessWidget {
  final int hints;
  final int coins;
  final VoidCallback onTap;

  const _HintRoundBtn({
    required this.hints,
    required this.coins,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFreeHint = hints > 0;
    final canAfford = coins >= 10;
    final isAd = !hasFreeHint && !canAfford;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isAd ? const Color(0xFF00C853) : const Color(0xFFFFA000),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isAd ? const Color(0xFF00C853) : const Color(0xFFFFA000)).withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(
              isAd ? Icons.play_arrow_rounded : Icons.lightbulb_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: isAd ? Colors.amber[800] : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                isAd ? 'AD' : (hasFreeHint ? '$hints' : '10🪙'),
                style: GoogleFonts.fredoka(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated Chip that pops and strikes through when word is found
class _WordBankChip extends StatefulWidget {
  final String word;
  final bool isFound;
  final Color wordColor;
  final bool isDark;

  const _WordBankChip({
    required this.word,
    required this.isFound,
    required this.wordColor,
    required this.isDark,
  });

  @override
  State<_WordBankChip> createState() => _WordBankChipState();
}

class _WordBankChipState extends State<_WordBankChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _popCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _popCtrl, curve: Curves.easeOut));

    if (widget.isFound) {
      _popCtrl.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _WordBankChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isFound && widget.isFound) {
      _popCtrl.forward(from: 0.0);
    } else if (oldWidget.isFound && !widget.isFound) {
      _popCtrl.reset();
    }
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFound = widget.isFound;
    final isDark = widget.isDark;

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isFound
                  ? (isDark
                      ? widget.wordColor.withOpacity(0.25)
                      : widget.wordColor.withOpacity(0.18))
                  : (isDark
                      ? const Color(0xFF1E293B)
                      : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isFound
                    ? widget.wordColor
                    : (isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0)),
                width: isFound ? 2.0 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isFound) ...[
                  Icon(Icons.check_rounded, color: widget.wordColor, size: 16),
                  const SizedBox(width: 4),
                ],
                Text(
                  widget.word,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: isFound
                        ? widget.wordColor
                        : (isDark ? Colors.white : const Color(0xFF1E293B)),
                    decoration: isFound ? TextDecoration.lineThrough : null,
                    decorationColor: widget.wordColor,
                    decorationThickness: 2.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Dynamic Theme Backdrop
class MidnightBackdrop extends StatelessWidget {
  final Widget child;
  const MidnightBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<GameProvider>().isDarkTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF0A0F1D), Color(0xFF0F172A), Color(0xFF1E293B)]
              : const [Color(0xFFF8FAFC), Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}
