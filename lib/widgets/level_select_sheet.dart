import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/stage_catalog.dart';
import '../providers/game_provider.dart';
import '../screens/game_screen.dart';
import '../screens/home_screen.dart' show slideRoute;

/// Virtualized grid of the 20-30 levels within one stage. Levels unlock
/// sequentially: a level is playable once the previous one has at least one
/// star, or it's the first level, or it's at/behind the player's current
/// position in this stage.
class LevelSelectSheet extends StatefulWidget {
  final int stageNumber;
  final GameProvider game;

  const LevelSelectSheet({super.key, required this.stageNumber, required this.game});

  static Future<void> show(
    BuildContext context, {
    required int stageNumber,
    required GameProvider game,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => LevelSelectSheet(stageNumber: stageNumber, game: game),
    );
  }

  @override
  State<LevelSelectSheet> createState() => _LevelSelectSheetState();
}

class _LevelSelectSheetState extends State<LevelSelectSheet> {
  late Future<List<int>> _starsFuture;

  @override
  void initState() {
    super.initState();
    final total = levelsInStage(widget.stageNumber);
    _starsFuture = Future.wait(
      List.generate(total, (i) => widget.game.storage.getStars(widget.stageNumber, i + 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final stage = widget.stageNumber;
    final info = stageInfoFor(stage);
    final total = info.levelsCount;
    final isDark = g.isDarkTheme;
    final isCurrentStage = stage == g.progressStage;

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
                child: Row(
                  children: [
                    Text(info.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Stage $stage · ${info.displayName}',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.fredoka(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$total Levels',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<int>>(
                  future: _starsFuture,
                  builder: (ctx, snap) {
                    final stars = snap.data;
                    return GridView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.82,
                      ),
                      itemCount: total,
                      itemBuilder: (ctx, i) {
                        final levelNumber = i + 1;
                        final isBoss = levelNumber == total;
                        final isCompleted = stars != null && stars[i] > 0;
                        final prevCompleted = i > 0 && stars != null && stars[i - 1] > 0;
                        final isCurrent = isCurrentStage && levelNumber == g.progressLevel;
                        final isPlayable = levelNumber == 1 ||
                            isCompleted ||
                            prevCompleted ||
                            (isCurrentStage && levelNumber <= g.progressLevel) ||
                            stage < g.progressStage;

                        return _LevelTile(
                          levelNumber: levelNumber,
                          isBoss: isBoss,
                          isCompleted: isCompleted,
                          isCurrent: isCurrent,
                          isPlayable: isPlayable,
                          isDark: isDark,
                          onTap: isPlayable
                              ? () {
                                  g.sound.playButtonTap();
                                  g.loadLevel(stage, levelNumber);
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(slideRoute(const GameScreen()));
                                }
                              : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LevelTile extends StatelessWidget {
  final int levelNumber;
  final bool isBoss;
  final bool isCompleted;
  final bool isCurrent;
  final bool isPlayable;
  final bool isDark;
  final VoidCallback? onTap;

  const _LevelTile({
    required this.levelNumber,
    required this.isBoss,
    required this.isCompleted,
    required this.isCurrent,
    required this.isPlayable,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const bossColor = Color(0xFFFFA000);
    final baseColor = isCompleted
        ? const Color(0xFFE91E63)
        : (isCurrent ? const Color(0xFF00C853) : (isDark ? const Color(0xFF1E293B) : Colors.white));

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (isCurrent)
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF00E676), width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: isBoss ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: isBoss ? BorderRadius.circular(12) : null,
                  color: isPlayable
                      ? (isBoss ? bossColor.withOpacity(isCompleted ? 1.0 : 0.85) : baseColor)
                      : (isDark ? const Color(0xFF1E293B).withOpacity(0.5) : const Color(0xFFE2E8F0)),
                  border: Border.all(
                    color: isPlayable
                        ? (isBoss ? bossColor : (isCurrent ? const Color(0xFF00E676) : Colors.white.withOpacity(0.4)))
                        : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                    width: isCurrent ? 2.2 : 1.8,
                  ),
                ),
                alignment: Alignment.center,
                child: !isPlayable
                    ? Icon(Icons.lock_rounded, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8), size: 18)
                    : isBoss
                        ? const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 20)
                        : isCompleted
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                            : Text(
                                '$levelNumber',
                                style: GoogleFonts.fredoka(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isCurrent ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF0F172A)),
                                ),
                              ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            isBoss ? 'BOSS' : '$levelNumber',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isCurrent
                  ? const Color(0xFF00E676)
                  : (isPlayable
                      ? (isDark ? Colors.white70 : const Color(0xFF0F172A))
                      : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))),
            ),
          ),
        ],
      ),
    );
  }
}
