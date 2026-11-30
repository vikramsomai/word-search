import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../data/categories.dart';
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

  static const List<_StageData> _allStages = [
    _StageData(1, 'Food', '🌭', Color(0xFFE91E63)),
    _StageData(2, 'Sports', '👟', Color(0xFF0288D1)),
    _StageData(3, 'Stationery', '✏️', Color(0xFF7B1FA2)),
    _StageData(4, 'Animals', '🦉', Color(0xFF00796B)),
    _StageData(5, 'Nature', '🌿', Color(0xFF388E3C)),
    _StageData(6, 'Transport', '🚚', Color(0xFFF57C00)),
    _StageData(7, 'Art', '🎨', Color(0xFFD81B60)),
    _StageData(8, 'Music', '🎸', Color(0xFF5E35B1)),
    _StageData(9, 'Space', '🚀', Color(0xFF303F9F)),
    _StageData(10, 'Weather', '❄️', Color(0xFF0097A7)),
    _StageData(11, 'Candy', '🍬', Color(0xFFC2185B)),
    _StageData(12, 'Fashion', '👠', Color(0xFF8E24AA)),
    _StageData(13, 'Magic', '🎩', Color(0xFF4527A0)),
    _StageData(14, 'Bakery', '🍪', Color(0xFFA1887F)),
    _StageData(15, 'Games', '🧩', Color(0xFFD32F2F)),
    _StageData(16, 'Time', '⏰', Color(0xFF1976D2)),
    _StageData(17, 'Halloween', '🎃', Color(0xFFE65100)),
    _StageData(18, 'Easter', '🥚', Color(0xFF689F38)),
    _StageData(19, 'Fitness', '🏋️', Color(0xFF5D4037)),
    _StageData(20, 'Travel', '🗺️', Color(0xFF00838F)),
    _StageData(21, 'Wild West', '🤠', Color(0xFF8D6E63)),
    _StageData(22, 'Castles', '🏰', Color(0xFF3949AB)),
    _StageData(23, 'Fantasy', '👻', Color(0xFF7E57C2)),
    _StageData(24, 'Library', '📚', Color(0xFF2E7D32)),
    _StageData(25, 'Comics', '💬', Color(0xFFEF6C00)),
    _StageData(26, 'Cinema', '🍿', Color(0xFFC62828)),
    _StageData(27, 'Medieval', '🛡️', Color(0xFF424242)),
    _StageData(28, 'Heroes', '🦸', Color(0xFF1565C0)),
  ];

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
                    stages: _allStages,
                    activeStage: currentStageNumber,
                    currentLevel: g.level,
                    onSelectStage: (stage) {
                      g.sound.playButtonTap();
                      // Find matching category or fallback
                      final matchingCat = appCategories.firstWhere(
                        (c) => c.name.toLowerCase() == stage.name.toLowerCase(),
                        orElse: () => appCategories.first,
                      );
                      g.newPuzzle(cat: matchingCat.name);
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
                          g.newPuzzle(cat: g.category);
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

// ── Stage Data Model ──

class _StageData {
  final int stageNumber;
  final String name;
  final String emoji;
  final Color color;

  const _StageData(this.stageNumber, this.name, this.emoji, this.color);
}

// ── Sinuous Winding Stage Map Grid & Canvas ──

class _StageMapGrid extends StatelessWidget {
  final List<_StageData> stages;
  final int activeStage;
  final int currentLevel;
  final ValueChanged<_StageData> onSelectStage;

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
        final rowStages = <_StageData>[];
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
                              color: isActive ? Colors.white : Colors.transparent,
                              width: 3.5,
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
