import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';

class PauseDialog extends StatefulWidget {
  final String title;
  final VoidCallback? onContinue;
  final VoidCallback? onExit;
  final VoidCallback? onRestart;

  const PauseDialog({
    super.key,
    this.title = 'Pause',
    this.onContinue,
    this.onExit,
    this.onRestart,
  });

  static Future<void> show(
    BuildContext context, {
    String title = 'Pause',
    VoidCallback? onContinue,
    VoidCallback? onExit,
    VoidCallback? onRestart,
  }) async {
    // Stop the puzzle clock while paused so time spent in this dialog
    // doesn't count against the player's star rating.
    GameProvider? game;
    try {
      game = context.read<GameProvider>();
    } catch (_) {}
    game?.userPaused = true;
    game?.pauseTimer();
    try {
      await showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black.withOpacity(0.65),
        builder: (ctx) => PauseDialog(
          title: title,
          onContinue: onContinue ?? () => Navigator.of(ctx).pop(),
          onExit: onExit,
          onRestart: onRestart,
        ),
      );
    } finally {
      game?.userPaused = false;
      game?.resumeTimer(); // no-op if the player exited to Home
    }
  }

  @override
  State<PauseDialog> createState() => _PauseDialogState();
}

class _PauseDialogState extends State<PauseDialog> {
  final _sound = SoundService();
  bool _vibration = true;
  bool _darkTheme = true;

  @override
  void initState() {
    super.initState();
    try {
      final g = context.read<GameProvider>();
      _darkTheme = g.isDarkTheme;
      _vibration = g.hapticsEnabled;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Main Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 24),
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 28),
            decoration: BoxDecoration(
              color: _darkTheme ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_darkTheme ? 0.5 : 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 3 Round Toggles: Music, Sound, Vibration
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _RoundToggle(
                      icon: Icons.music_note_rounded,
                      label: 'Music',
                      isActive: !_sound.isMusicMuted,
                      isDark: _darkTheme,
                      onTap: () {
                        setState(() {
                          _sound.toggleMusic();
                        });
                        StorageService().setMusicEnabled(_sound.isBgmEnabled);
                        if (!_sound.isMuted) _sound.playButtonTap();
                      },
                    ),
                    _RoundToggle(
                      icon: Icons.volume_up_rounded,
                      label: 'Sound',
                      isActive: !_sound.isMuted,
                      isDark: _darkTheme,
                      onTap: () {
                        setState(() {
                          try {
                            context.read<GameProvider>().toggleSound();
                          } catch (_) {
                            _sound.toggleMute();
                          }
                        });
                        if (!_sound.isMuted) _sound.playButtonTap();
                      },
                    ),
                    _RoundToggle(
                      icon: Icons.vibration_rounded,
                      label: 'Vibration',
                      isActive: _vibration,
                      isDark: _darkTheme,
                      onTap: () {
                        setState(() {
                          _vibration = !_vibration;
                          try {
                            context.read<GameProvider>().toggleHaptics();
                          } catch (_) {}
                        });
                        _sound.playButtonTap();
                        if (_vibration) HapticFeedback.selectionClick();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Theme Switcher Tile
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: _darkTheme ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Theme',
                        style: GoogleFonts.fredoka(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: _darkTheme ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() => _darkTheme = false);
                              _sound.playButtonTap();
                              try {
                                context.read<GameProvider>().setDarkTheme(false);
                              } catch (_) {}
                            },
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                  color: !_darkTheme
                                      ? const Color(0xFF1E88E5)
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.wb_sunny_rounded,
                                size: 18,
                                color: Color(0xFFFFA000),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () {
                              setState(() => _darkTheme = true);
                              _sound.playButtonTap();
                              try {
                                context.read<GameProvider>().setDarkTheme(true);
                              } catch (_) {}
                            },
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF0F172A),
                                border: Border.all(
                                  color: _darkTheme
                                      ? const Color(0xFF1E88E5)
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.nightlight_round,
                                size: 18,
                                color: Color(0xFF90CAF9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // CONTINUE Button
                _Pill3DButton(
                  text: 'CONTINUE',
                  color: const Color(0xFF00C853),
                  shadowColor: const Color(0xFF007E33),
                  onTap: () {
                    _sound.playButtonTap();
                    widget.onContinue?.call();
                  },
                ),
                const SizedBox(height: 14),

                // EXIT Button
                if (widget.onExit != null)
                  _Pill3DButton(
                    text: 'EXIT',
                    color: const Color(0xFF90A4AE),
                    shadowColor: const Color(0xFF546E7A),
                    onTap: () {
                      _sound.playButtonTap();
                      widget.onExit?.call();
                    },
                  ),
              ],
            ),
          ),

          // Top Ribbon Banner "Pause" / "Settings"
          Positioned(
            top: 0,
            left: 20,
            right: 20,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFF1E88E5),
                borderRadius: BorderRadius.circular(27),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                widget.title,
                style: GoogleFonts.fredoka(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),

          // Red Circular "X" Close Button
          Positioned(
            top: 2,
            right: 10,
            child: GestureDetector(
              onTap: () {
                _sound.playButtonTap();
                Navigator.of(context).pop();
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE53935),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _RoundToggle({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isActive ? const Color(0xFF00C853) : const Color(0xFFEF5350);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor,
              boxShadow: [
                BoxShadow(
                  color: bgColor.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill3DButton extends StatelessWidget {
  final String text;
  final Color color;
  final Color shadowColor;
  final VoidCallback onTap;

  const _Pill3DButton({
    required this.text,
    required this.color,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: GoogleFonts.fredoka(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
