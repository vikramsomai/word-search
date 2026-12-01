import 'package:flutter/material.dart';

/// Drawn coin glyph used everywhere the game shows its currency, replacing
/// the raw 🪙 emoji so coins render with the same icon language (gradient
/// badge + Material icon) as every other control in the app.
class CoinIcon extends StatelessWidget {
  final double size;

  const CoinIcon({super.key, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFFFA000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(Icons.paid_rounded, color: Colors.white, size: size * 0.62),
    );
  }
}
