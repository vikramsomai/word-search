import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/game_provider.dart';
import 'coin_icon.dart';

/// Spoiler-free Daily Result Summary Card with Share action.
class DailySummaryDialog extends StatelessWidget {
  final VoidCallback onDismiss;

  const DailySummaryDialog({
    super.key,
    required this.onDismiss,
  });

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _generateShareText(GameProvider game) {
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final timeStr = _formatTime(game.elapsedSeconds);
    final wordCount = game.puzzle?.words.length ?? 0;

    final buffer = StringBuffer();
    buffer.writeln('🧩 Word Search Daily Challenge');
    buffer.writeln('📅 Date: $dateStr');
    buffer.writeln('⏱️ Time: $timeStr');
    buffer.writeln('🔥 Streak: ${game.dailyStreak} days');
    buffer.writeln('💡 Hints: ${game.hintsUsedInPuzzle}');
    buffer.writeln('⭐ Stars: ${'⭐' * game.starsEarned}');
    buffer.writeln('');

    // Generate spoiler-free color blocks for each word
    final blockEmojis = ['🟩', '🟦', '🟨', '🟪', '🟧', '🟥'];
    if (game.puzzle != null) {
      for (int i = 0; i < game.puzzle!.words.length; i++) {
        final w = game.puzzle!.words[i];
        final block = blockEmojis[i % blockEmojis.length];
        buffer.writeln(block * w.word.length);
      }
    }
    buffer.writeln('');
    buffer.writeln('Solved all $wordCount words offline in Word Search.');
    buffer.writeln(
      'Play Word Search: Puzzle Game: https://play.google.com/store/apps/details?id=com.stellorin.wordsearch.puzzle',
    );
    return buffer.toString();
  }

  Future<void> _shareResult(BuildContext context, GameProvider game) async {
    final shareText = _generateShareText(game);
    try {
      await Share.share(
        shareText,
        subject: 'Word Search Daily Challenge Result',
      );
    } catch (_) {
      // Safe fallback to system clipboard if share sheet fails
      await Clipboard.setData(ClipboardData(text: shareText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Result copied to clipboard. Paste and share anywhere.'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final isDark = game.isDarkTheme;

    final bgGrad = isDark
        ? const LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
        : const LinearGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          );

    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    final blockColors = [
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFFEF4444),
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: bgGrad,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.6 : 0.15),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Top Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.5),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF10B981)),
                  SizedBox(width: 6),
                  Text(
                    'Daily Challenge Solved',
                    style: TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Text(
              'Daily Challenge Complete',
              style: TextStyle(
                color: titleColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Here is your spoiler-free summary card',
              style: TextStyle(color: subColor, fontSize: 13),
            ),
            if (game.dailyStreakMilestoneLabel.isNotEmpty && game.dailyStreakBonusCoins > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withOpacity(0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 15,
                      color: Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${game.dailyStreakMilestoneLabel} (+${game.dailyStreakBonusCoins} Coins)',
                      style: const TextStyle(
                        color: Color(0xFFF59E0B),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Metrics Row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MetricItem(
                    iconWidget: Icon(
                      Icons.timer_rounded,
                      size: 18,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                    label: 'Time',
                    value: _formatTime(game.elapsedSeconds),
                    isDark: isDark,
                  ),
                  _MetricItem(
                    iconWidget: const Icon(
                      Icons.local_fire_department_rounded,
                      size: 18,
                      color: Color(0xFFF97316),
                    ),
                    label: 'Streak',
                    value: '${game.dailyStreak}d',
                    isDark: isDark,
                  ),
                  _MetricItem(
                    iconWidget: const Icon(
                      Icons.lightbulb_rounded,
                      size: 18,
                      color: Color(0xFFF59E0B),
                    ),
                    label: 'Hints',
                    value: '${game.hintsUsedInPuzzle}',
                    isDark: isDark,
                  ),
                  _MetricItem(
                    iconWidget: const CoinIcon(size: 18),
                    label: 'Reward',
                    value: '+${game.levelRewardCoins}',
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Spoiler-Free Word Match Matrix
            Text(
              'Word Pattern (Spoiler-Free)',
              style: TextStyle(
                color: subColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0B132B) : const Color(0xFFEDE9FE).withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  if (game.puzzle != null)
                    for (int i = 0; i < game.puzzle!.words.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int c = 0; c < game.puzzle!.words[i].word.length; c++)
                              Container(
                                width: 14,
                                height: 14,
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: blockColors[i % blockColors.length],
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Action Buttons
            Row(
              children: [
                // Share Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _shareResult(context, game),
                    icon: const Icon(Icons.share_rounded, size: 18, color: Colors.white),
                    label: const Text(
                      'Share Card',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Done Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onDismiss();
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final Widget iconWidget;
  final String label;
  final String value;
  final bool isDark;

  const _MetricItem({
    required this.iconWidget,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        iconWidget,
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
