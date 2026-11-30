import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/sound_service.dart';
import '../services/ad_service.dart';
import '../widgets/word_grid.dart';
import '../widgets/level_complete_dialog.dart';
import '../widgets/midnight_backdrop.dart';
import '../widgets/pause_dialog.dart';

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

    if (g.allFound && !_dialogShown) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => LevelCompleteDialog(game: g),
          ).then((_) {
            if (mounted) {
              _dialogShown = false;
              Navigator.of(context).pop();
            }
          });
        }
      });
    }

    return Scaffold(
      body: MidnightBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // ── Header Bar matching com.mobilegame.wordsearch ──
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
                          onContinue: () => Navigator.of(context).pop(),
                          onExit: () {
                            Navigator.of(context).pop(); // pop dialog
                            Navigator.of(context).pop(); // pop game screen
                          },
                        );
                      },
                    ),
                    const SizedBox(width: 12),

                    // Centered Level Title
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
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
                            g.daily ? 'Daily Challenge' : 'Level ${g.level}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: g.isDarkTheme ? const Color(0xFF90CAF9) : const Color(0xFF1E88E5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Extra Word Book Icon (Rewarded Ad: +50 Coins)
                    _RoundActionBtn(
                      icon: Icons.menu_book_rounded,
                      color: const Color(0xFFFFA000),
                      iconColor: Colors.white,
                      onTap: () {
                        g.sound.playButtonTap();
                        AdService().showRewardedAd(
                          context,
                          rewardDescription: 'Bonus Book: Claim +50 Coins 🪙!',
                          onRewardEarned: () {
                            g.coins += 50;
                            g.storage.setCoins(g.coins);
                            g.sound.playWordFound();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '🎉 Claimed +50 Bonus Coins!',
                                  style: GoogleFonts.fredoka(),
                                ),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: const Color(0xFF00C853),
                              ),
                            );
                          },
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
                      onTap: () {
                        g.sound.playButtonTap();
                        g.newPuzzle(cat: g.category);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // ── Word Bank Card (Placed above the grid, matching reference game) ──
              if (g.puzzle != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: g.isDarkTheme ? const Color(0xFF111C33) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: g.isDarkTheme ? const Color(0xFF24365D) : const Color(0xFFE2E8F0),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(g.isDarkTheme ? 0.30 : 0.10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _WordBankGrid(
                      words: g.puzzle!.wordList,
                      foundWords: g.foundWords,
                      hintedWord: _getHintedWord(g),
                      isDark: g.isDarkTheme,
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // ── Word Grid Board ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: g.puzzle != null
                      ? WordGrid(game: g)
                      : const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String? _getHintedWord(GameProvider g) {
    if (g.highlightedHintIndex == null || g.puzzle == null) return null;
    final hintIdx = g.highlightedHintIndex!;
    final r = hintIdx ~/ g.puzzle!.size;
    final c = hintIdx % g.puzzle!.size;
    for (final w in g.puzzle!.words) {
      if (!g.foundWords.contains(w.word) && w.startRow == r && w.startCol == c) {
        return w.word;
      }
    }
    return null;
  }
}

// ── Word Bank Grid (2 or 3 columns matching reference game) ──

class _WordBankGrid extends StatelessWidget {
  final List<String> words;
  final Set<String> foundWords;
  final String? hintedWord;
  final bool isDark;

  const _WordBankGrid({
    required this.words,
    required this.foundWords,
    this.hintedWord,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colCount = words.length <= 6 ? 2 : 3;
    final itemWidth = (MediaQuery.of(context).size.width - 80) / colCount;

    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      runSpacing: 8,
      spacing: 12,
      children: words.map((w) {
        return _WordBankChip(
          word: w,
          isFound: foundWords.contains(w),
          isHinted: w == hintedWord,
          isDark: isDark,
          width: itemWidth,
        );
      }).toList(),
    );
  }
}

class _WordBankChip extends StatefulWidget {
  final String word;
  final bool isFound;
  final bool isHinted;
  final bool isDark;
  final double width;

  const _WordBankChip({
    required this.word,
    required this.isFound,
    required this.isHinted,
    required this.isDark,
    required this.width,
  });

  @override
  State<_WordBankChip> createState() => _WordBankChipState();
}

class _WordBankChipState extends State<_WordBankChip> with SingleTickerProviderStateMixin {
  late AnimationController _popCtrl;
  late Animation<double> _scaleAnim;
  bool _wasFound = false;

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.25).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.25, end: 1.0).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 55,
      ),
    ]).animate(_popCtrl);

    _wasFound = widget.isFound;
  }

  @override
  void didUpdateWidget(covariant _WordBankChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_wasFound && widget.isFound) {
      _wasFound = true;
      _popCtrl.forward(from: 0.0);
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
      child: SizedBox(
        width: widget.width,
        child: Center(
          child: widget.isHinted
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFA000),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.word,
                    style: GoogleFonts.fredoka(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                )
              : Text(
                  widget.word,
                  style: GoogleFonts.fredoka(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: widget.isFound
                        ? (widget.isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))
                        : (widget.isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B)),
                    letterSpacing: 1.0,
                    decoration: widget.isFound ? TextDecoration.lineThrough : TextDecoration.none,
                    decorationColor: widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    decorationThickness: 2.5,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Circular Action Buttons ──

class _RoundActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _RoundActionBtn({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
    );
  }
}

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
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFFA000),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFA000).withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          Positioned(
            bottom: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hints > 0 ? '$hints' : '10',
                    style: GoogleFonts.fredoka(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Text('🪙', style: TextStyle(fontSize: 8)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
