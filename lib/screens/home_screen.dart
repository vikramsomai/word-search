import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../data/stages_data.dart';
import '../widgets/midnight_backdrop.dart';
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
  Widget build(BuildContext context) {
    final g = context.watch<GameProvider>();
    final isDailyDone = g.isDailyCompletedToday;

    // Calculate which stage is active based on overall level
    final currentStageNumber = ((g.level - 1) ~/ 9) + 1;

    return Scaffold(
      body: MidnightBackdrop(
        child: SafeArea(
          child: Stack(
            children: [
              // ── Top Header Bar matching com.mobilegame.wordsearch ──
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

                      // Coins Display Pill with Green '+'
                      _CoinsPill(coins: g.coins),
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
                    activeStage: currentStageNumber,
                    currentLevel: g.level,
                    onSelectStage: (stage) {
                      g.sound.playButtonTap();
                      g.newPuzzle(cat: stage.name);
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
                    // Big Green "LEVEL X" 3D Pill Button
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          g.sound.playButtonTap();
                          final curStage = all100Stages[(currentStageNumber - 1).clamp(0, all100Stages.length - 1)];
                          g.newPuzzle(cat: curStage.name);
                          Navigator.of(context).push(_slideRoute(const GameScreen()));
                        },
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF007E33),
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'LEVEL ${g.level}',
                            style: GoogleFonts.fredoka(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Round Blue "DAILY" Button
                    _DailyDockButton(
                      isDone: isDailyDone,
                      onTap: () {
                        g.sound.playButtonTap();
                        g.newPuzzle(dailyMode: true);
                        Navigator.of(context).push(_slideRoute(const GameScreen()));
                      },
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

  PageRouteBuilder _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (c, a, b) => page,
      transitionsBuilder: (c, a, b, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}

// ── Sinuous Winding Stage Map Grid & Canvas ──

class _StageMapGrid extends StatelessWidget {
  final List<StageData> stages;
  final int activeStage;
  final int currentLevel;
  final ValueChanged<StageData> onSelectStage;

  const _StageMapGrid({
    required this.stages,
    required this.activeStage,
    required this.currentLevel,
    required this.onSelectStage,
  });

  @override
  Widget build(BuildContext context) {
    const cols = 4;
    final rowCount = (stages.length / cols).ceil();

    return Column(
      children: List.generate(rowCount, (r) {
        // Snake order: even rows left-to-right (0..3), odd rows right-to-left (3..0)
        final isEvenRow = r % 2 == 0;
        final rowStages = <StageData>[];
        for (int c = 0; c < cols; c++) {
          final idx = r * cols + (isEvenRow ? c : (cols - 1 - c));
          if (idx < stages.length) {
            rowStages.add(stages[idx]);
          }
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: rowStages.map((st) {
              final isUnlocked = st.stageNumber <= activeStage;
              final isActive = st.stageNumber == activeStage;
              final progressPct = isActive ? '${((currentLevel - 1) % 9 + 1) * 11}%' : '100%';

              return GestureDetector(
                onTap: isUnlocked ? () => onSelectStage(st) : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        // Stage Circle
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isUnlocked ? st.color : const Color(0xFF1E293B),
                            border: Border.all(
                              color: isActive
                                  ? Colors.white
                                  : (st.isMilestone ? const Color(0xFFFFD700) : Colors.transparent),
                              width: st.isMilestone ? 4.0 : 3.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (isUnlocked ? st.color : Colors.black).withOpacity(0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: isUnlocked
                              ? Text(
                                  st.emoji,
                                  style: const TextStyle(fontSize: 32),
                                )
                              : const Icon(
                                  Icons.lock_rounded,
                                  color: Colors.white70,
                                  size: 28,
                                ),
                        ),

                        // Milestone Crown / Star Badge
                        if (st.isMilestone && isUnlocked)
                          const Positioned(
                            top: -8,
                            right: -4,
                            child: Text(
                              '👑',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),

                        // Active Stage Progress Percentage Badge
                        if (isActive)
                          Positioned(
                            top: -6,
                            left: -6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.25),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Text(
                                progressPct,
                                style: GoogleFonts.fredoka(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Stage ${st.stageNumber}',
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isUnlocked ? Colors.white : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }
}

// ── Top Bar Coins Pill ──

class _CoinsPill extends StatelessWidget {
  final int coins;
  const _CoinsPill({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

// ── Bottom Dock Daily Button ──

class _DailyDockButton extends StatelessWidget {
  final bool isDone;
  final VoidCallback onTap;

  const _DailyDockButton({required this.isDone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF1976D2),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF0D47A1),
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 22),
                const SizedBox(height: 2),
                Text(
                  'DAILY',
                  style: GoogleFonts.fredoka(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          if (!isDone)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text(
                  '!',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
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
