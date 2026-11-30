import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/stages_data.dart';
import '../providers/game_provider.dart';
import '../widgets/get_coins_dialog.dart';
import '../widgets/pause_dialog.dart';
import 'game_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameProvider>();
    final isDailyDone = g.isDailyCompletedToday;
    final currentStage = g.currentStage;
    final unlockedStage = g.unlockedStage;

    return Scaffold(
      body: MidnightBackdrop(
        child: SafeArea(
          child: Stack(
            children: [
              // ── Top Header Bar matching top mobile puzzle games ──
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      // Settings Gear Button (Round Blue)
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
                      ),

                      // "Levels" Title Center
                      Expanded(
                        child: Text(
                          'Levels',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.fredoka(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: g.isDarkTheme ? Colors.white : const Color(0xFF0F172A),
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),

                      // Coins Display Pill with functional Green '+'
                      _CoinsPill(
                        coins: g.coins,
                        onTap: () {
                          g.sound.playButtonTap();
                          showDialog(
                            context: context,
                            builder: (_) => GetCoinsDialog(game: g),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // ── Scrollable Winding Stage Map ──
              Positioned.fill(
                top: 64,
                bottom: 84, // Space for bottom dock
                child: SingleChildScrollView(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  physics: const BouncingScrollPhysics(),
                  child: _StageMapGrid(
                    stages: all100Stages,
                    activeStage: currentStage,
                    unlockedStage: unlockedStage,
                    onSelectStage: (stage) {
                      g.sound.playButtonTap();
                      g.loadStage(stage.stageNumber);
                      Navigator.of(context).push(_slideRoute(const GameScreen()));
                    },
                  ),
                ),
              ),

              // ── Bottom Floating Dock ──
              Positioned(
                bottom: 12,
                left: 20,
                right: 20,
                child: Row(
                  children: [
                    // Big Green "STAGE X" 3D Pill Button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          g.sound.playButtonTap();
                          g.loadStage(currentStage);
                          Navigator.of(context).push(_slideRoute(const GameScreen()));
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
                          child: Text(
                            'STAGE $currentStage',
                            style: GoogleFonts.fredoka(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 2.0,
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

                    const SizedBox(width: 14),

                    // Square Blue "DAILY" Button
                    GestureDetector(
                      onTap: () {
                        g.sound.playButtonTap();
                        g.loadStage(1, dailyMode: true);
                        Navigator.of(context).push(_slideRoute(const GameScreen()));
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
                              top: -4,
                              right: -4,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF1744),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  '!',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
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

  static Route _slideRoute(Widget page) {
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
}

// ── Sinuous Winding Stage Map Grid & Canvas ──

class _StageMapGrid extends StatelessWidget {
  final List<StageData> stages;
  final int activeStage;
  final int unlockedStage;
  final ValueChanged<StageData> onSelectStage;

  const _StageMapGrid({
    required this.stages,
    required this.activeStage,
    required this.unlockedStage,
    required this.onSelectStage,
  });

  @override
  Widget build(BuildContext context) {
    const cols = 4;
    final rowCount = (stages.length / cols).ceil();

    return Column(
      children: List.generate(rowCount, (rowIdx) {
        final isEvenRow = rowIdx % 2 == 0;
        final startIdx = rowIdx * cols;
        final rowStages = <StageData>[];

        for (int c = 0; c < cols; c++) {
          final idx = startIdx + c;
          if (idx < stages.length) {
            rowStages.add(stages[idx]);
          }
        }

        final orderedStages = isEvenRow ? rowStages : rowStages.reversed.toList();

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: orderedStages.map((st) {
              final isUnlocked = st.stageNumber <= unlockedStage;
              final isActive = st.stageNumber == activeStage;
              final isCompleted = st.stageNumber < unlockedStage;

              return GestureDetector(
                onTap: isUnlocked ? () => onSelectStage(st) : null,
                child: SizedBox(
                  width: 68,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Stage Circle
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isUnlocked
                                  ? LinearGradient(
                                      colors: isActive
                                          ? [const Color(0xFF00E676), const Color(0xFF00C853)]
                                          : [st.color, st.color.withOpacity(0.8)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : const LinearGradient(
                                      colors: [Color(0xFF334155), Color(0xFF1E293B)],
                                    ),
                              boxShadow: [
                                if (isUnlocked)
                                  BoxShadow(
                                    color: (isActive ? const Color(0xFF00C853) : st.color).withOpacity(0.4),
                                    blurRadius: isActive ? 12 : 6,
                                    offset: const Offset(0, 4),
                                  ),
                              ],
                              border: Border.all(
                                color: isActive
                                    ? Colors.white
                                    : (isUnlocked ? Colors.white.withOpacity(0.4) : const Color(0xFF475569)),
                                width: isActive ? 3.0 : 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: isUnlocked
                                ? (isCompleted
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 28)
                                    : Text(st.emoji, style: const TextStyle(fontSize: 26)))
                                : const Icon(Icons.lock_rounded, color: Color(0xFF64748B), size: 22),
                          ),

                          // Milestone Crown Badge on stages 10, 20, 30... 100
                          if (st.isMilestone)
                            Positioned(
                              top: -8,
                              right: -4,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFA000),
                                  shape: BoxShape.circle,
                                ),
                                child: const Text('👑', style: TextStyle(fontSize: 12)),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Stage Label
                      Text(
                        'Stage ${st.stageNumber}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.fredoka(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? const Color(0xFF00E676)
                              : (isUnlocked ? Colors.white70 : const Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }
}

// ── Coins Display Pill with functional Green '+' ──

class _CoinsPill extends StatelessWidget {
  final int coins;
  final VoidCallback onTap;

  const _CoinsPill({required this.coins, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF334155), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🪙', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              '$coins',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF00C853),
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
          ],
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

  const _RoundActionBtn({
    required this.icon,
    required this.color,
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
