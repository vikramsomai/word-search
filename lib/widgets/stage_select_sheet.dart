import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/stage_catalog.dart';
import '../providers/game_provider.dart';
import 'level_select_sheet.dart';

/// Virtualized grid of the 50 stages within one chapter. Opened from the
/// chapter list on `HomeScreen`; tapping an unlocked stage opens the
/// per-stage [LevelSelectSheet].
class StageSelectSheet extends StatelessWidget {
  final int chapterNumber;
  final GameProvider game;

  const StageSelectSheet({
    super.key,
    required this.chapterNumber,
    required this.game,
  });

  static Future<void> show(
    BuildContext context, {
    required int chapterNumber,
    required GameProvider game,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StageSelectSheet(chapterNumber: chapterNumber, game: game),
    );
  }

  @override
  Widget build(BuildContext context) {
    final range = chapterStageRange(chapterNumber);
    final isDark = game.isDarkTheme;
    final currentStage = game.progressStage;
    final unlockedStage = game.unlockedStage;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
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
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Text(
                  'Chapter $chapterNumber · Stages ${range.start}-${range.end}',
                  style: GoogleFonts.fredoka(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: range.end - range.start + 1,
                  itemBuilder: (ctx, i) {
                    final stageNumber = range.start + i;
                    final isUnlocked = stageNumber <= unlockedStage;
                    final isActive = stageNumber == currentStage;
                    final isCompleted = stageNumber < unlockedStage;

                    return _StageTile(
                      stageNumber: stageNumber,
                      isActive: isActive,
                      isUnlocked: isUnlocked,
                      isCompleted: isCompleted,
                      isDark: isDark,
                      onTap: isUnlocked
                          ? () {
                              game.sound.playButtonTap();
                              Navigator.of(context).pop();
                              LevelSelectSheet.show(context, stageNumber: stageNumber, game: game);
                            }
                          : null,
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

class _StageTile extends StatelessWidget {
  final int stageNumber;
  final bool isActive;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isDark;
  final VoidCallback? onTap;

  const _StageTile({
    required this.stageNumber,
    required this.isActive,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final info = stageInfoFor(stageNumber);
    final isChapterFinale = stageNumber % stagesPerChapter == 0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (isActive)
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF00E676), width: 3.0),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withOpacity(0.55),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnlocked
                      ? (isCompleted
                          ? const Color(0xFFE91E63)
                          : (isActive
                              ? const Color(0xFF00C853)
                              : (isDark ? const Color(0xFF1E293B) : Colors.white)))
                      : (isDark ? const Color(0xFF1E293B).withOpacity(0.5) : const Color(0xFFE2E8F0)),
                  border: Border.all(
                    // Even locked tiles get a faint tint of their own theme
                    // color instead of a flat neutral gray, as a subtle
                    // category tag while the stage is still inaccessible.
                    color: isUnlocked
                        ? (isActive
                            ? const Color(0xFF00E676)
                            : (isCompleted ? Colors.white.withOpacity(0.4) : info.color.withOpacity(0.6)))
                        : info.color.withOpacity(0.28),
                    width: isActive ? 2.5 : 2.0,
                  ),
                  boxShadow: isUnlocked
                      ? [
                          BoxShadow(
                            color: isCompleted
                                ? const Color(0xFFE91E63).withOpacity(0.35)
                                : (isActive
                                    ? const Color(0xFF00C853).withOpacity(0.35)
                                    : Colors.black.withOpacity(isDark ? 0.3 : 0.08)),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: isUnlocked
                    ? (isCompleted
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 26)
                        : Text(info.emoji, style: const TextStyle(fontSize: 24)))
                    // Locked stages still preview their own theme emoji (dimmed)
                    // instead of a uniform generic icon, so the stage map keeps
                    // reading as varied even before it's reached.
                    : Opacity(
                        opacity: 0.35,
                        child: Text(info.emoji, style: const TextStyle(fontSize: 22)),
                      ),
              ),
              // Lock badge on locked stages, distinguishing them from the
              // dimmed-but-visible theme preview above.
              if (!isUnlocked)
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      size: 11,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ),
              // Chapter-finale crown badge (the 50th stage of each chapter).
              if (isChapterFinale)
                Positioned(
                  top: -8,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Color(0xFFFFA000), shape: BoxShape.circle),
                    child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$stageNumber',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: isActive
                  ? const Color(0xFF00E676)
                  : (isUnlocked
                      ? (isDark ? Colors.white70 : const Color(0xFF0F172A))
                      : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))),
            ),
          ),
        ],
      ),
    );
  }
}
