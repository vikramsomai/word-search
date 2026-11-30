import 'dart:math';
import 'package:flutter/material.dart';

/// Reusable midnight backdrop matching com.mobilegame.wordsearch:
/// Deep dark navy gradient, subtle twinkling stars, and silhouette mountains at the base.
class MidnightBackdrop extends StatelessWidget {
  final Widget child;
  const MidnightBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base dark navy gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF070D1E), // Deep midnight navy
                Color(0xFF0F1A35),
                Color(0xFF162547), // Slightly lighter near horizon
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        // Starfield and silhouette mountains
        const Positioned.fill(
          child: CustomPaint(
            painter: _MidnightPainter(),
          ),
        ),
        // Content
        Positioned.fill(child: child),
      ],
    );
  }
}

class _MidnightPainter extends CustomPainter {
  const _MidnightPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _drawStars(canvas, size);
    _drawMountains(canvas, size);
  }

  void _drawStars(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.35);
    final glowPaint = Paint()..color = const Color(0xFF90CAF9).withOpacity(0.2);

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
        // Soft glowing circular star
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

    // Back mountain layer (dark navy-blue silhouette)
    final backPaint = Paint()..color = const Color(0xFF0D172A).withOpacity(0.85);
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

    // Front mountain & pine-tree silhouettes (deep dark shade)
    final frontPaint = Paint()..color = const Color(0xFF070B14);
    final frontPath = Path()
      ..moveTo(0, h * 0.88)
      ..lineTo(w * 0.12, h * 0.84)
      ..lineTo(w * 0.28, h * 0.87)
      ..lineTo(w * 0.52, h * 0.82)
      ..lineTo(w * 0.75, h * 0.86)
      ..lineTo(w * 0.92, h * 0.83)
      ..lineTo(w, h * 0.85)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
