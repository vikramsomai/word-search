import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/customization_catalog.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import 'coin_icon.dart';

/// Modal dialog allowing players to view their coin balance and earn free coins
/// by watching optional Rewarded Video Ads or progressing through the game.
///
/// Features:
/// - Safe offline / ad-not-ready handling (never crashes or freezes without Wi-Fi).
/// - Dynamic theming (Daylight Porcelain & Midnight Slate).
/// - Transparent reward attribution with audio feedback.
class CoinShopDialog extends StatefulWidget {
  final GameProvider game;
  const CoinShopDialog({super.key, required this.game});

  @override
  State<CoinShopDialog> createState() => _CoinShopDialogState();
}

class _CoinShopDialogState extends State<CoinShopDialog> {
  bool _isLoadingAd = false;
  String? _statusMessage;
  bool _statusIsSuccess = false;

  void _onWatchAdTapped() async {
    if (_isLoadingAd) return;

    setState(() {
      _isLoadingAd = true;
      _statusMessage = null;
      _statusIsSuccess = false;
    });

    widget.game.sound.playButtonTap();

    try {
      final success = await AdService().showRewardedAd(
        context,
        rewardDescription: 'Free Coins: +30 Coins',
        onRewardEarned: () {
          widget.game.addCoins(30);
          if (mounted) {
            setState(() {
              _statusMessage = '+30 Free Coins added to your balance.';
              _statusIsSuccess = true;
            });
          }
        },
      );

      if (!success && mounted) {
        setState(() {
          _statusMessage = 'Video ad not available right now. Please try again shortly.';
          _statusIsSuccess = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = 'Could not load video. Please check your connection.';
          _statusIsSuccess = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAd = false;
        });
      }
    }
  }

  Future<void> _onSelectPalette(BoardPalette palette) async {
    final ok = await widget.game.selectOrBuyBoardPalette(palette.id);
    if (!mounted) return;
    setState(() {
      if (ok) {
        _statusMessage = '${palette.name} board palette active.';
        _statusIsSuccess = true;
      } else {
        final needed = palette.cost - widget.game.coins;
        _statusMessage = 'Need $needed more coins to unlock ${palette.name}.';
        _statusIsSuccess = false;
      }
    });
  }

  Future<void> _onSelectTrail(SwipeTrailStyle trail) async {
    final ok = await widget.game.selectOrBuySwipeTrail(trail.id);
    if (!mounted) return;
    setState(() {
      if (ok) {
        _statusMessage = '${trail.name} swipe trail active.';
        _statusIsSuccess = true;
      } else {
        final needed = trail.cost - widget.game.coins;
        _statusMessage = 'Need $needed more coins to unlock ${trail.name}.';
        _statusIsSuccess = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final isDark = g.isDarkTheme;
    final maxHeight = MediaQuery.of(context).size.height * 0.84;

    return AnimatedBuilder(
      animation: g,
      builder: (context, _) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          constraints: BoxConstraints(maxHeight: maxHeight),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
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
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
            // Coin Icon
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFA000).withOpacity(0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const CoinIcon(size: 72),
            ),

            const SizedBox(height: 16),

            // Title
            Text(
              'Coin Shop',
              style: GoogleFonts.fredoka(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),

            // Current Balance
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Your Balance: ',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${g.coins}',
                  style: GoogleFonts.fredoka(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 5),
                const CoinIcon(size: 15),
              ],
            ),

            const SizedBox(height: 22),

            // Rewarded Video Ad Card — the whole card is tappable, not just
            // the small FREE button, so a tap anywhere here reliably plays
            // the tap sound and triggers the ad.
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _isLoadingAd ? null : _onWatchAdTapped,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF00C853).withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C853).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Color(0xFF00C853),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Watch Video',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                              ),
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Free +30',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF00C853),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const CoinIcon(size: 14),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: ElevatedButton(
                          onPressed: _isLoadingAd ? null : _onWatchAdTapped,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00C853),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            elevation: 3,
                            minimumSize: Size.zero,
                          ),
                          child: _isLoadingAd
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Watch Ad (+30)',
                                    maxLines: 1,
                                    style: GoogleFonts.fredoka(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (_statusMessage != null) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _statusIsSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                    size: 16,
                    color: _statusIsSuccess ? const Color(0xFF00C853) : const Color(0xFFEF4444),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _statusMessage!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _statusIsSuccess ? const Color(0xFF00C853) : const Color(0xFFEF4444),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 18),

            // Live Mini-Preview of Active Board Theme & Swipe Trail
            _buildLivePreviewCard(
              palette: g.activeBoardPalette,
              trail: g.activeSwipeTrail,
              isDark: isDark,
            ),

            const SizedBox(height: 16),

            // Board Themes (Coin Sink Customization)
            _buildSectionHeader(
              Icons.palette_rounded,
              'Board Themes',
              isDark,
            ),
            const SizedBox(height: 8),
            ...allBoardPalettes.map((palette) {
              final unlocked = g.unlockedBoardPalettes.contains(palette.id);
              final selected = g.selectedBoardPaletteId == palette.id;
              return _buildCosmeticRow(
                title: palette.name,
                swatchColor: palette.previewSwatch(isDark),
                accentDotColor: palette.wordColors.first,
                unlocked: unlocked,
                selected: selected,
                cost: palette.cost,
                canAfford: g.coins >= palette.cost,
                isDark: isDark,
                onTap: () => _onSelectPalette(palette),
              );
            }),

            const SizedBox(height: 14),

            // Swipe Trail Styles (Coin Sink Customization)
            _buildSectionHeader(
              Icons.gesture_rounded,
              'Swipe Trails',
              isDark,
            ),
            const SizedBox(height: 8),
            ...allSwipeTrails.map((trail) {
              final unlocked = g.unlockedSwipeTrails.contains(trail.id);
              final selected = g.selectedSwipeTrailId == trail.id;
              return _buildCosmeticRow(
                title: trail.name,
                swatchColor: trail.primaryColor(isDark),
                accentDotColor: trail.secondaryColor ?? trail.primaryColor(isDark),
                unlocked: unlocked,
                selected: selected,
                cost: trail.cost,
                canAfford: g.coins >= trail.cost,
                isDark: isDark,
                onTap: () => _onSelectTrail(trail),
              );
            }),

            const SizedBox(height: 16),

            // Gameplay Coin Earning Tips
            Column(
              children: [
                _buildTipRow(Icons.emoji_events_rounded, 'Win Stages: +25 to +63 Coins', isDark),
                const SizedBox(height: 8),
                _buildTipRow(Icons.calendar_month_rounded, 'Daily Challenge: +50 Coins + Streak Bonuses', isDark),
                const SizedBox(height: 8),
                _buildTipRow(Icons.menu_book_rounded, 'Extra Words: +25 Coins every 5 bonus words', isDark),
              ],
            ),

            const SizedBox(height: 16),

            // Close Button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  g.sound.playButtonTap();
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.fredoka(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
      ),
    );
  }

  Widget _buildLivePreviewCard({
    required BoardPalette palette,
    required SwipeTrailStyle trail,
    required bool isDark,
  }) {
    final boardBg = isDark ? palette.darkBoardBg : palette.lightBoardBg;
    final tileBg = isDark ? palette.darkTileBg : palette.lightTileBg;
    final border = isDark ? palette.darkBorder : palette.lightBorder;
    final trailColor = trail.primaryColor(isDark);
    const previewLetters = ['W', 'O', 'R', 'D'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: boardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Preview',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  '${palette.name} · ${trail.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: trail.isGradient && trail.secondaryColor != null
                  ? LinearGradient(colors: [trailColor, trail.secondaryColor!])
                  : null,
              color: trail.isGradient ? null : trailColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: previewLetters.map((ch) {
                return Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: tileBg.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    ch,
                    style: GoogleFonts.fredoka(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFF59E0B)),
        const SizedBox(width: 6),
        Text(
          title,
          style: GoogleFonts.fredoka(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildCosmeticRow({
    required String title,
    required Color swatchColor,
    required Color accentDotColor,
    required bool unlocked,
    required bool selected,
    required int cost,
    required bool canAfford,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final borderColor = selected
        ? const Color(0xFF10B981)
        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
    final rowBg = selected
        ? const Color(0xFF10B981).withOpacity(isDark ? 0.14 : 0.08)
        : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: rowBg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: selected ? 1.5 : 1.0),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: swatchColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white24 : Colors.black12,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accentDotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Equipped',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  )
                else if (unlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Equip',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: canAfford
                          ? const Color(0xFFF59E0B).withOpacity(0.18)
                          : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$cost',
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: canAfford
                                ? const Color(0xFFF59E0B)
                                : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const CoinIcon(size: 13),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipRow(IconData icon, String label, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFF59E0B)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ),
      ],
    );
  }
}
