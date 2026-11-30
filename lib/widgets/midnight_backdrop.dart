import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

/// Reusable adaptive backdrop matching com.mobilegame.wordsearch:
/// Supports Dark (Midnight navy with diamond stars & dark mountain silhouettes)
/// and Light (Crisp sunny day sky with serene hills & soft sparkles).
class MidnightBackdrop extends StatelessWidget {
  final Widget child;
  const MidnightBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    bool isDark = true;
    try {
      isDark = context.select<GameProvider, bool>((g) => g.isDarkTheme);
    } catch (_) {
      // Fallback if GameProvider not in tree
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      child: Stack(
        children: [
          // Base gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [
                        Color(0xFF070D1E), // Deep midnight navy
                        Color(0xFF0F1A35),
                        Color(0xFF162547), // Slightly lighter near horizon
                      ]
                    : const [
                        Color(0xFF90CAF9), // Bright crisp blue sky
                        Color(0xFFBBDEFB),
                        Color(0xFFE3F2FD), // Soft misty horizon
                      ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // Starfield / sparkles and silhouette mountains
          Positioned.fill(
            child: CustomPaint(
              painter: _MidnightPainter(isDark: isDark),
            ),
          ),
          // Content
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _MidnightPainter extends CustomPainter {
  final bool isDark;
  const _MidnightPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    _drawStars(canvas, size);
    _drawMountains(canvas, size);
  }

  void _drawStars(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.35)
          : const Color(0xFF1E88E5).withOpacity(0.18);
    final glowPaint = Paint()
      ..color = isDark
          ? const Color(0xFF90CAF9).withOpacity(0.20)
          : Colors.white.withOpacity(0.40);

    // Deterministic pseudo-random stars based on fixed seed
    final rng = Random(42);
    for (int i = 0; i < 45; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * (size.height * 0.65);
      final radius = 0.8 + rng.nextDouble() * 1.4;

      if (i % 7 == 0) {
        // Diamond 4-point sparkle for prominent stars
        _drawDiamondStar(canvas, Offset(x, y), radius * 2.2, paint);
      } else {
        // Soft glowing circular star / sparkle
        canvas.drawCircle(Offset(x, y), radius * 1.8, glowPaint);
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  void _drawDiamondStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + size, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + size)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - size, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - size)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawMountains(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back mountain layer (dark navy-blue in dark mode, gentle blue hills in light mode)
    final backPaint = Paint()
      ..color = isDark
          ? const Color(0xFF0D172A).withOpacity(0.85)
          : const Color(0xFF64B5F6).withOpacity(0.40);
    final backPath = Path()
      ..moveTo(0, h * 0.82)
      ..lineTo(w * 0.18, h * 0.74)
      ..lineTo(w * 0.42, h * 0.79)
      ..lineTo(w * 0.68, h * 0.72)
      ..lineTo(w * 0.88, h * 0.77)
      ..lineTo(w, h * 0.73)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(backPath, backPaint);

    // Front mountain / pine silhouettes
    final frontPaint = Paint()
      ..color = isDark
          ? const Color(0xFF070D1E)
          : const Color(0xFF42A5F5).withOpacity(0.45);
    final frontPath = Path()
      ..moveTo(0, h * 0.88)
      ..lineTo(w * 0.12, h * 0.83)
      ..lineTo(w * 0.32, h * 0.86)
      ..lineTo(w * 0.55, h * 0.81)
      ..lineTo(w * 0.78, h * 0.85)
      ..lineTo(w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant _MidnightPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
