import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/books_data.dart';
import '../data/stage_catalog.dart';
import '../providers/game_provider.dart';
import '../tools/store_screenshots_screen.dart';
import '../widgets/coin_icon.dart';
import '../widgets/coin_shop_dialog.dart';
import '../widgets/midnight_backdrop.dart';
import '../widgets/pause_dialog.dart';
import '../widgets/postcard.dart';
import '../widgets/stage_select_sheet.dart';
import '../widgets/stamps_dialog.dart';
import 'game_screen.dart';

// Fixed card height used both by the chapter ListView.builder items and the
// "Jump to Current" scroll-offset math below.
const double kChapterCardHeight = 92.0;
const double kChapterCardGap = 12.0;

/// Slide-in push transition shared by the home screen and the stage/level
/// selector sheets when launching [GameScreen].
Route slideRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, anim, secAnim) => page,
    transitionsBuilder: (context, anim, secAnim, child) {
      final tween = Tween(begin: const Offset(1, 0), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(position: anim.drive(tween), child: child);
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  /// Scrolls the chapter list to the chapter containing [stage] (0-indexed
  /// math off the fixed `kChapterCardHeight`/`kChapterCardGap` item size).
  void _scrollToChapterOf(int stage) {
    if (!_scrollCtrl.hasClients) return;
    final chapterIndex = chapterForStage(stage) - 1;
    final target = chapterIndex * (kChapterCardHeight + kChapterCardGap);
    final maxExtent = _scrollCtrl.position.maxScrollExtent;
    _scrollCtrl.animateTo(
      target.clamp(0.0, maxExtent),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameProvider>();
    final isDailyDone = g.isDailyCompletedToday;
    // Saved progression, not the last board played (which may be the
    // Daily Challenge or a replayed older level).
    final currentStage = g.progressStage;
    final currentLevel = g.progressLevel;
    final unlockedStage = g.unlockedStage;
    final isDark = g.isDarkTheme;
    final totalInCurrentStage = levelsInStage(currentStage);

    return Scaffold(
      body: MidnightBackdrop(
        child: SafeArea(
          child: Stack(
            children: [
              // ── Top Header Bar with High-Contrast Spacing ──
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      // Settings Gear Button (Round Blue)
                      // Debug-only: long-press opens the internal Store
                      // Screenshot Studio (never reachable in release builds).
                      _RoundActionBtn(
                        icon: Icons.settings_rounded,
                        color: const Color(0xFF1E88E5),
                        onTap: () {
                          g.sound.playButtonTap();
                          PauseDialog.show(
                            context,
                            title: 'Settings',
                            onContinue: () => Navigator.of(context).pop(),
                          );
                        },
                        onLongPress: kDebugMode
                            ? () {
                                g.sound.playButtonTap();
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const StoreScreenshotsScreen()),
                                );
                              }
                            : null,
                      ),
                      const SizedBox(width: 8),

                      // Collectible Stamps Trophy Button (Round Amber)
                      _RoundActionBtn(
                        icon: Icons.emoji_events_rounded,
                        color: const Color(0xFFF59E0B),
                        onTap: () {
                          g.sound.playButtonTap();
                          showDialog(
                            context: context,
                            builder: (_) => const StampsDialog(),
                          );
                        },
                      ),

                      // "Levels" Title Center
                      Expanded(
                        child: Text(
                          'Levels',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),

                      // Coins Display Pill with functional Green '+'
                      _CoinsPill(
                        coins: g.coins,
                        isDark: isDark,
                        onTap: () {
                          g.sound.playButtonTap();
                          showDialog(
                            context: context,
                            builder: (_) => CoinShopDialog(game: g),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // ── Chapter Shelf: horizontal journey-progress strip ──
              Positioned(
                top: 64,
                left: 0,
                right: 0,
                height: 116,
                child: _ChapterShelf(
                  unlockedStage: unlockedStage,
                  isDark: isDark,
                  onSelectChapter: (chapterIndex) => _scrollToChapterOf(
                    chapterStageRange(chapterIndex + 1).start,
                  ),
                ),
              ),

              // ── Virtualized Chapter List (1,000 stages, 20 chapters) ──
              Positioned.fill(
                top: 180,
                bottom: 84, // Space for bottom floating dock
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  physics: const BouncingScrollPhysics(),
                  itemCount: totalChapters,
                  itemBuilder: (context, i) {
                    final chapter = allChapters[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: kChapterCardGap),
                      child: SizedBox(
                        height: kChapterCardHeight,
                        child: _ChapterCard(
                          chapter: chapter,
                          currentStage: currentStage,
                          unlockedStage: unlockedStage,
                          isDark: isDark,
                          onTap: unlockedStage >= chapter.startStage
                              ? () {
                                  g.sound.playButtonTap();
                                  StageSelectSheet.show(context, chapterNumber: chapter.chapterNumber, game: g);
                                }
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ── Daily Streak Pill (bottom-left above dock) ──
              if (g.dailyStreak > 0)
                Positioned(
                  bottom: 92,
                  left: 20,
                  child: GestureDetector(
                    onTap: () {
                      g.sound.playButtonTap();
                      g.loadLevel(1, 1, dailyMode: true);
                      Navigator.of(context).push(slideRoute(const GameScreen()));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFF59E0B),
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${g.dailyStreak}d Streak',
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // ── "Jump to Current" floating button ──
              Positioned(
                bottom: 92,
                right: 20,
                child: GestureDetector(
                  onTap: () {
                    g.sound.playButtonTap();
                    _scrollToChapterOf(currentStage);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.my_location_rounded, color: Color(0xFF00C853), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Jump to Current',
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Bottom Floating Dock ──
              Positioned(
                bottom: 16,
                left: 20,
                right: 20,
                child: Row(
                  children: [
                    // Big Green "STAGE X • LEVEL Y/Z" 3D Pill Button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          g.sound.playButtonTap();
                          g.loadLevel(currentStage, currentLevel);
                          Navigator.of(context).push(slideRoute(const GameScreen()));
                        },
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00E676), Color(0xFF00C853)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00C853).withOpacity(0.45),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                            border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
                          ),
                          alignment: Alignment.center,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                            g.isEndless
                                ? 'STAGE $currentStage • $currentLevel ENDLESS'
                                : 'STAGE $currentStage • $currentLevel/$totalInCurrentStage',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: GoogleFonts.fredoka(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.0,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Square Blue "DAILY" Button
                    GestureDetector(
                      onTap: () {
                        g.sound.playButtonTap();
                        g.loadLevel(1, 1, dailyMode: true);
                        Navigator.of(context).push(slideRoute(const GameScreen()));
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF29B6F6), Color(0xFF0288D1)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0288D1).withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(color: Colors.white.withOpacity(0.35), width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 24),
                                Text(
                                  'DAILY',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isDailyDone)
                            Positioned(
                              top: -3,
                              right: -3,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF1744),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                              ),
                            )
                          else if (g.dailyStreak > 0)
                            Positioned(
                              top: -6,
                              right: -6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 10,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 1),
                                    Text(
                                      '${g.dailyStreak}',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Chapter Shelf: horizontal journey-progress strip ──

class _ChapterShelf extends StatelessWidget {
  final int unlockedStage;
  final bool isDark;
  final ValueChanged<int> onSelectChapter;

  const _ChapterShelf({
    required this.unlockedStage,
    required this.isDark,
    required this.onSelectChapter,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      physics: const BouncingScrollPhysics(),
      itemCount: allChapters.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, i) {
        final chapter = allChapters[i];
        final completed = (unlockedStage - chapter.startStage).clamp(0, stagesPerChapter);
        final locked = unlockedStage < chapter.startStage;

        return GestureDetector(
          onTap: () => onSelectChapter(i),
          child: Postcard(
            bookNumber: chapter.chapterNumber,
            title: chapter.title,
            icon: chapter.icon,
            color: chapter.color,
            locked: locked,
            progressLabel: '$completed/$stagesPerChapter',
            width: 110,
            height: 90,
          ),
        );
      },
    );
  }
}

// ── Chapter Card: one row in the virtualized chapter list ──

class _ChapterCard extends StatelessWidget {
  final ChapterData chapter;
  final int currentStage;
  final int unlockedStage;
  final bool isDark;
  final VoidCallback? onTap;

  const _ChapterCard({
    required this.chapter,
    required this.currentStage,
    required this.unlockedStage,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final completed = (unlockedStage - chapter.startStage).clamp(0, stagesPerChapter);
    final locked = onTap == null;
    final isCurrentChapter = currentStage >= chapter.startStage && currentStage <= chapter.endStage;
    final accent = locked ? Colors.grey : chapter.color;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isCurrentChapter ? const Color(0xFF00E676) : accent.withOpacity(0.3),
            width: isCurrentChapter ? 2.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(chapter.icon, color: accent, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Chapter ${chapter.chapterNumber}: ${chapter.title}',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.fredoka(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chapter.stageRangeLabel,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (locked)
              Icon(Icons.lock_rounded, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8), size: 22)
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completed/$stagesPerChapter',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Coins Display Pill with functional Green '+' ──

class _CoinsPill extends StatefulWidget {
  final int coins;
  final bool isDark;
  final VoidCallback onTap;

  const _CoinsPill({
    required this.coins,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_CoinsPill> createState() => _CoinsPillState();
}

class _CoinsPillState extends State<_CoinsPill> with SingleTickerProviderStateMixin {
  late final AnimationController _popCtrl;
  late final Animation<double> _popAnim;

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _popAnim = Tween<double>(begin: 1.0, end: 1.22)
        .chain(CurveTween(curve: Curves.easeOutBack))
        .animate(_popCtrl);
  }

  @override
  void didUpdateWidget(covariant _CoinsPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Pop the coin count whenever it increases (a reward was just earned).
    if (widget.coins > oldWidget.coins) {
      _popCtrl.forward(from: 0.0).then((_) {
        if (mounted) _popCtrl.reverse();
      });
    }
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coins = widget.coins;
    final isDark = widget.isDark;
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _popAnim,
        child: Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B).withOpacity(0.85)
              : Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CoinIcon(size: 18),
            const SizedBox(width: 6),
            Text(
              '$coins',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00C853),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00C853).withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
          ],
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
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _RoundActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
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
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
