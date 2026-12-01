import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/stage_catalog.dart';
import '../data/word_clues.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../widgets/anchored_banner_ad.dart';
import '../widgets/coin_icon.dart';
import '../widgets/extra_words_dialog.dart';
import '../widgets/level_complete_dialog.dart';
import '../widgets/midnight_backdrop.dart';
import '../widgets/pause_dialog.dart';
import '../widgets/word_grid.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  bool _dialogShown = false;
  final Set<String> _manuallyRevealedWords = {};
  late final GameProvider _game;

  @override
  void initState() {
    super.initState();
    _game = context.read<GameProvider>();
    _game.gameScreenActive = true;
    _game.resumeTimer();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<GameProvider>().sound.startBgm();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Don't count time while the app is in the background.
    if (state == AppLifecycleState.resumed) {
      _game.resumeTimer();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _game.pauseTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game.gameScreenActive = false;
    _game.pauseTimer();
    SoundService().stopBgm();
    super.dispose();
  }

  void _toggleManualWordReveal(String word) {
    context.read<GameProvider>().sound.playButtonTap();
    setState(() {
      if (_manuallyRevealedWords.contains(word)) {
        _manuallyRevealedWords.remove(word);
      } else {
        _manuallyRevealedWords.add(word);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameProvider>();
    final isDark = g.isDarkTheme;

    // Stage Victory Handling: seamless progression for stages 1 to 99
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
          _manuallyRevealedWords.clear();
          if (action == 'home') {
            Navigator.of(context).pop();
          } else {
            // Stay directly in GameScreen — loadLevel()/nextLevel()/nextStage()
            // already swapped in the next board without returning Home.
            setState(() {});
          }
        });
      });
    }

    return Scaffold(
      body: MidnightBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── Header Bar with High-Contrast Themed Controls ──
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
                            g.resetCurrentPuzzle();
                          },
                          onExit: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
                    const SizedBox(width: 12),

                    // Stage Name & Stage/Level HUD
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            g.category,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              letterSpacing: 0.5,
                            ),
                          ),
                          if (g.daily)
                            Text(
                              'Daily Challenge',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? const Color(0xFF90CAF9) : const Color(0xFF1E88E5),
                              ),
                            )
                          else
                            _StageLevelHud(
                              stage: g.currentStage,
                              level: g.currentLevel,
                              isEndless: g.isEndless,
                              isBoss: g.isBossLevelNow,
                              isDark: isDark,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Riddle / Clue Mode Toggle
                    _RoundActionBtn(
                      icon: g.isRiddleMode ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      color: g.isRiddleMode ? const Color(0xFF8B5CF6) : const Color(0xFF64748B),
                      iconColor: Colors.white,
                      tooltip: g.isRiddleMode ? 'Riddle Mode Active' : 'Enable Riddle Mode',
                      onTap: () {
                        g.sound.playButtonTap();
                        g.toggleRiddleMode();
                      },
                    ),
                    const SizedBox(width: 8),

                    // Extra Word Book Icon (Opens clean ExtraWordsDialog - NEVER an ad)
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

                    // Hint Button (Free Hints > 50 Coins > Rewarded Ad Prompt)
                    _HintRoundBtn(
                      hints: g.hints,
                      coins: g.coins,
                      hintCost: GameProvider.hintCost,
                      onTap: () {
                        if (g.hints <= 0 && g.coins < GameProvider.hintCost) {
                          g.sound.playButtonTap();
                          _showHintAdPrompt(context, g);
                        } else {
                          g.hint();
                        }
                      },
                    ),
                  ],
                ),
              ),

              // ── Active Combo Streak Banner ──
              if (g.comboStreak > 1) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6D00), Color(0xFFFF9100)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6D00).withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 6),
                            Text(
                              'COMBO x${g.comboStreak}!',
                              style: GoogleFonts.fredoka(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '+${g.comboStreak * 2} BONUS',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFFFE082),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  const CoinIcon(size: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${g.comboRemainingSeconds}s',
                          style: GoogleFonts.fredoka(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // ── Clue / Riddle Status Indicator ──
              if (g.isRiddleMode) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withOpacity(0.22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFA78BFA).withOpacity(0.7),
                        width: 1.4,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🔮', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 6),
                        Text(
                          'RIDDLE MODE: Tap chips to reveal spelling',
                          style: GoogleFonts.fredoka(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFD9C7FF),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 4),

              // ── Responsive 2-Column Word Bank Display with Riddle Clue Support ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: _buildWordBankGrid(g),
              ),

              const SizedBox(height: 6),

              // ── Main Game Board with Keyed Stage Refresh ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: WordGrid(
                            key: ValueKey('grid_${g.currentStage}_${g.currentLevel}_${g.puzzle?.grid.length}'),
                            game: g,
                          ),
                        ),
                      ),
                      _WordsFoundBar(
                        found: g.foundWords.length,
                        total: g.puzzle?.words.length ?? 0,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Collapsible Anchored Adaptive Banner Ad at Bottom ──
              const AnchoredBannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }

  void _showHintAdPrompt(BuildContext context, GameProvider g) {
    final isDark = g.isDarkTheme;
    showDialog(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.45 : 0.15),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA000), Color(0xFFFF6D00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFA000).withOpacity(0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 16),
              Text(
                'Need a Hint?',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You have 0 free hints and less than ${GameProvider.hintCost} coins. Watch a quick sponsor video to get 1 Free Hint immediately!',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        g.sound.playButtonTap();
                        Navigator.of(dialogCtx).pop();
                      },
                      child: Text(
                        'CANCEL',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.of(dialogCtx).pop();
                        final earned = await AdService().showRewardedAd(
                          context,
                          rewardDescription: 'Free Hint: Reveal Starting Letter 💡!',
                          onRewardEarned: () {
                            g.grantFreeHintAndActivate();
                          },
                        );
                        if (!earned && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No free hint this time. The video ad was unavailable or not finished.'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                      label: Text(
                        'WATCH VIDEO',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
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
            final isManuallyRevealed = _manuallyRevealedWords.contains(w.word);

            // In Riddle Mode: display 1-line clue or masked spelling
            final displayText = (!g.isRiddleMode || isFound || isManuallyRevealed)
                ? w.word
                : WordClueService.getMaskedSpelling(w.word);

            final clueSubtitle = g.isRiddleMode && !isFound
                ? WordClueService.getClue(w.word, category: g.category)
                : null;

            return SizedBox(
              width: colWidth,
              child: GestureDetector(
                onTap: g.isRiddleMode && !isFound
                    ? () => _toggleManualWordReveal(w.word)
                    : null,
                child: _WordBankChip(
                  word: displayText,
                  subtitle: clueSubtitle,
                  isFound: isFound,
                  wordColor: wordColor,
                  isDark: g.isDarkTheme,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// "STAGE X • Y/Z" HUD line with a slim stage-progress bar and a
/// boss-crown badge on a stage's final level. Scales down via FittedBox
/// instead of ellipsizing, so the label never truncates with "...".
class _StageLevelHud extends StatelessWidget {
  final int stage;
  final int level;
  final bool isEndless;
  final bool isBoss;
  final bool isDark;

  const _StageLevelHud({
    required this.stage,
    required this.level,
    required this.isEndless,
    required this.isBoss,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final total = levelsInStage(stage);
    final progress = isEndless ? 1.0 : (level / total).clamp(0.0, 1.0);
    final labelColor = isDark ? const Color(0xFF90CAF9) : const Color(0xFF1E88E5);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isEndless ? 'STAGE $stage • $level ENDLESS' : 'STAGE $stage • $level/$total',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: labelColor,
                  ),
                ),
              ),
            ),
            if (isBoss) ...[
              const SizedBox(width: 4),
              const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFA000), size: 14),
            ],
          ],
        ),
        const SizedBox(height: 3),
        SizedBox(
          width: 90,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
              color: isBoss ? const Color(0xFFFFA000) : labelColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact "words found" progress readout shown beneath the grid, filling
/// the leftover vertical space on tall screens with live stage progress.
class _WordsFoundBar extends StatelessWidget {
  final int found;
  final int total;
  final bool isDark;

  const _WordsFoundBar({
    required this.found,
    required this.total,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();
    final progress = (found / total).clamp(0.0, 1.0);
    final allFound = found >= total;
    final mutedColor = isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                allFound ? Icons.check_circle_rounded : Icons.search_rounded,
                size: 15,
                color: allFound ? const Color(0xFF00C853) : mutedColor,
              ),
              const SizedBox(width: 6),
              Text(
                '$found / $total words found',
                style: GoogleFonts.fredoka(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 140,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: progress),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (ctx, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                  color: allFound ? const Color(0xFF00C853) : const Color(0xFF1E88E5),
                ),
              ),
            ),
          ),
        ],
      ),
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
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
  }
}

/// Circular Hint Button displaying Free Hint Count, Coin Cost, or Ad Badge
class _HintRoundBtn extends StatelessWidget {
  final int hints;
  final int coins;
  final int hintCost;
  final VoidCallback onTap;

  const _HintRoundBtn({
    required this.hints,
    required this.coins,
    required this.hintCost,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFreeHint = hints > 0;
    final canAfford = coins >= hintCost;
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
          // Badge sits fully below the circle so it never covers the
          // lightbulb glyph, instead of overlapping the bottom-right rim.
          Positioned(
            left: 0,
            right: 0,
            bottom: -14,
            child: Center(
              child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: isAd ? Colors.amber[800] : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: isAd || hasFreeHint
                  ? Text(
                      isAd ? 'AD' : '$hints',
                      style: GoogleFonts.fredoka(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$hintCost',
                          style: GoogleFonts.fredoka(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const CoinIcon(size: 9),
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

/// Animated Chip that pops and strikes through when a target word is solved,
/// and supports clue subtitles in riddle mode.
class _WordBankChip extends StatefulWidget {
  final String word;
  final String? subtitle;
  final bool isFound;
  final Color wordColor;
  final bool isDark;

  const _WordBankChip({
    required this.word,
    this.subtitle,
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
    return ScaleTransition(
      scale: _scaleAnim,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: widget.isFound
              ? widget.wordColor.withOpacity(0.92)
              : (widget.isDark
                  ? const Color(0xFF1E293B).withOpacity(0.85)
                  : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.isFound
                ? widget.wordColor
                : (widget.isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.isFound
                  ? widget.wordColor.withOpacity(0.35)
                  : Colors.black.withOpacity(widget.isDark ? 0.2 : 0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isFound) ...[
                  const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(scale: anim, child: child),
                    ),
                    // Keyed by the displayed text so a riddle-mode manual
                    // reveal (masked spelling <-> real word) animates too,
                    // not just the found/unfound state.
                    child: Text(
                      widget.word,
                      key: ValueKey(widget.word),
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: widget.isFound
                            ? Colors.white
                            : (widget.isDark ? Colors.white : const Color(0xFF0F172A)),
                        decoration: widget.isFound ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.white,
                        decorationThickness: 2.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                widget.subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  fontStyle: FontStyle.italic,
                  height: 1.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
