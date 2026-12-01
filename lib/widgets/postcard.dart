import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A vector postcard/badge for a completed (or in-progress) Book/Chapter.
/// Drawn entirely with CustomPainter: a framed card body, a postmark-style
/// cancellation circle in the corner, and a ribbon banner carrying the title.
class Postcard extends StatelessWidget {
  final int bookNumber;
  final String title;
  final IconData icon;
  final Color color;
  final bool locked;
  final String? progressLabel;
  final double width;
  final double height;

  const Postcard({
    super.key,
    required this.bookNumber,
    required this.title,
    required this.icon,
    required this.color,
    required this.locked,
    this.progressLabel,
    this.width = 140,
    this.height = 100,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _PostcardPainter(color: color, locked: locked),
            ),
          ),

          // Book number tag, top-left
          Positioned(
            top: height * 0.07,
            left: width * 0.07,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: (locked ? Colors.grey : color).withOpacity(0.18),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'BOOK $bookNumber',
                style: GoogleFonts.fredoka(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: locked ? Colors.grey.shade500 : color,
                ),
              ),
            ),
          ),

          // Center theme icon or lock glyph
          Positioned(
            top: height * 0.18,
            left: 0,
            right: 0,
            child: Center(
              child: locked
                  ? Icon(Icons.lock_rounded, size: height * 0.3, color: Colors.grey.shade400)
                  : Icon(icon, size: height * 0.32, color: color),
            ),
          ),

          // Title ribbon banner at the bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: height * 0.08,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: locked ? Colors.grey.shade400 : color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  locked ? (progressLabel ?? 'Locked') : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.fredoka(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostcardPainter extends CustomPainter {
  final Color color;
  final bool locked;

  _PostcardPainter({required this.color, required this.locked});

  @override
  void paint(Canvas canvas, Size size) {
    final base = locked ? Colors.grey : color;
    final rect = Offset.zero & size;
    final outerRRect = RRect.fromRectAndRadius(rect, Radius.circular(size.height * 0.12));

    // Paper body with a soft diagonal tint.
    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [base.withOpacity(locked ? 0.10 : 0.20), base.withOpacity(locked ? 0.04 : 0.08)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawRRect(outerRRect, fillPaint);

    final outerBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = base.withOpacity(locked ? 0.35 : 0.85);
    canvas.drawRRect(outerRRect, outerBorder);

    // Inset frame line, classic postcard look.
    final innerRect = rect.deflate(size.shortestSide * 0.09);
    final innerRRect = RRect.fromRectAndRadius(innerRect, Radius.circular(size.height * 0.08));
    final innerBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = base.withOpacity(locked ? 0.25 : 0.45);
    canvas.drawRRect(innerRRect, innerBorder);

    // Postmark cancellation mark, top-right corner.
    final postmarkCenter = Offset(size.width * 0.83, size.height * 0.26);
    final postmarkRadius = size.height * 0.15;
    final postmarkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = base.withOpacity(locked ? 0.25 : 0.55);
    canvas.drawCircle(postmarkCenter, postmarkRadius, postmarkPaint);
    canvas.drawCircle(postmarkCenter, postmarkRadius * 0.68, postmarkPaint);

    for (int i = 0; i < 10; i++) {
      final angle = (i / 10) * 2 * pi;
      final dir = Offset(cos(angle), sin(angle));
      canvas.drawLine(
        postmarkCenter + dir * postmarkRadius * 1.08,
        postmarkCenter + dir * postmarkRadius * 1.32,
        postmarkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PostcardPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.locked != locked;
  }
}
