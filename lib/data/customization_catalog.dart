import 'package:flutter/material.dart';

/// Unlockable color palette applied to the puzzle board container, grid tiles,
/// and solved word highlights while preserving Daylight/Midnight contrast.
class BoardPalette {
  final String id;
  final String name;
  final int cost;
  final Color lightBoardBg;
  final Color darkBoardBg;
  final Color lightTileBg;
  final Color darkTileBg;
  final Color lightBorder;
  final Color darkBorder;
  final List<Color> wordColors;

  const BoardPalette({
    required this.id,
    required this.name,
    required this.cost,
    required this.lightBoardBg,
    required this.darkBoardBg,
    required this.lightTileBg,
    required this.darkTileBg,
    required this.lightBorder,
    required this.darkBorder,
    required this.wordColors,
  });

  Color previewSwatch(bool isDark) => isDark ? darkTileBg : lightTileBg;
}

/// Unlockable swipe trail style rendered during active letter-grid drags.
class SwipeTrailStyle {
  final String id;
  final String name;
  final int cost;
  final Color lightColor;
  final Color darkColor;
  final Color? secondaryColor;
  final bool isGradient;
  final bool isRibbon;
  final bool hasSparkles;

  const SwipeTrailStyle({
    required this.id,
    required this.name,
    required this.cost,
    required this.lightColor,
    required this.darkColor,
    this.secondaryColor,
    this.isGradient = false,
    this.isRibbon = false,
    this.hasSparkles = false,
  });

  Color primaryColor(bool isDark) => isDark ? darkColor : lightColor;
}

const List<BoardPalette> allBoardPalettes = [
  BoardPalette(
    id: 'classic',
    name: 'Classic',
    cost: 0,
    lightBoardBg: Colors.white,
    darkBoardBg: Color(0xFF111C33),
    lightTileBg: Color(0xFFF1F5F9),
    darkTileBg: Color(0xFF1B2945),
    lightBorder: Color(0xFFE2E8F0),
    darkBorder: Color(0xFF24365D),
    wordColors: [
      Color(0xFFFF6B6B),
      Color(0xFF4ECDC4),
      Color(0xFFFFD166),
      Color(0xFF6B5B95),
      Color(0xFF88D49E),
      Color(0xFF1A936F),
      Color(0xFFF38181),
      Color(0xFF3B82F6),
      Color(0xFFF97316),
      Color(0xFF10B981),
    ],
  ),
  BoardPalette(
    id: 'warm_parchment',
    name: 'Warm Parchment',
    cost: 120,
    lightBoardBg: Color(0xFFFFFBF2),
    darkBoardBg: Color(0xFF1F1914),
    lightTileBg: Color(0xFFF6EDE0),
    darkTileBg: Color(0xFF2C241C),
    lightBorder: Color(0xFFE6D7C3),
    darkBorder: Color(0xFF43362B),
    wordColors: [
      Color(0xFFD97706),
      Color(0xFFC2410C),
      Color(0xFF0D9488),
      Color(0xFF4F46E5),
      Color(0xFFB45309),
      Color(0xFF059669),
      Color(0xFFBE185D),
      Color(0xFF2563EB),
      Color(0xFFEA580C),
      Color(0xFF65A30D),
    ],
  ),
  BoardPalette(
    id: 'forest_sage',
    name: 'Forest Sage',
    cost: 150,
    lightBoardBg: Color(0xFFF9FCF9),
    darkBoardBg: Color(0xFF0E211C),
    lightTileBg: Color(0xFFE9F4EC),
    darkTileBg: Color(0xFF163029),
    lightBorder: Color(0xFFCDE3D3),
    darkBorder: Color(0xFF244A3F),
    wordColors: [
      Color(0xFF2E7D32),
      Color(0xFF00897B),
      Color(0xFF558B2F),
      Color(0xFFF59E0B),
      Color(0xFF0288D1),
      Color(0xFF6D4C41),
      Color(0xFF00ACC1),
      Color(0xFF43A047),
      Color(0xFFFB8C00),
      Color(0xFF26A69A),
    ],
  ),
  BoardPalette(
    id: 'royal_amber',
    name: 'Royal Amber',
    cost: 180,
    lightBoardBg: Color(0xFFFFFDF7),
    darkBoardBg: Color(0xFF1C1710),
    lightTileBg: Color(0xFFFEF3C7),
    darkTileBg: Color(0xFF2A2116),
    lightBorder: Color(0xFFFDE68A),
    darkBorder: Color(0xFF473720),
    wordColors: [
      Color(0xFFB45309),
      Color(0xFF0369A1),
      Color(0xFF7C3AED),
      Color(0xFF047857),
      Color(0xFFBE123C),
      Color(0xFFD97706),
      Color(0xFF1D4ED8),
      Color(0xFF0F766E),
      Color(0xFF9333EA),
      Color(0xFFCA8A04),
    ],
  ),
  BoardPalette(
    id: 'deep_ocean',
    name: 'Deep Ocean',
    cost: 220,
    lightBoardBg: Color(0xFFF5FAFD),
    darkBoardBg: Color(0xFF0B1C2E),
    lightTileBg: Color(0xFFE5F2FA),
    darkTileBg: Color(0xFF132A42),
    lightBorder: Color(0xFFC5E0F2),
    darkBorder: Color(0xFF224264),
    wordColors: [
      Color(0xFF0284C7),
      Color(0xFF0D9488),
      Color(0xFF2563EB),
      Color(0xFFF97316),
      Color(0xFF0891B2),
      Color(0xFF4F46E5),
      Color(0xFF10B981),
      Color(0xFFE11D48),
      Color(0xFF0EA5E9),
      Color(0xFF6366F1),
    ],
  ),
];

const List<SwipeTrailStyle> allSwipeTrails = [
  SwipeTrailStyle(
    id: 'capsule',
    name: 'Classic Capsule',
    cost: 0,
    lightColor: Color(0xFF2563EB),
    darkColor: Color(0xFF00B0FF),
  ),
  SwipeTrailStyle(
    id: 'gradient_ribbon',
    name: 'Gradient Ribbon',
    cost: 100,
    lightColor: Color(0xFF0F766E),
    darkColor: Color(0xFF2DD4BF),
    secondaryColor: Color(0xFF3B82F6),
    isGradient: true,
    isRibbon: true,
  ),
  SwipeTrailStyle(
    id: 'soft_glow',
    name: 'Soft Glow Trail',
    cost: 160,
    lightColor: Color(0xFFD97706),
    darkColor: Color(0xFFFBBF24),
    secondaryColor: Color(0xFFFDE68A),
  ),
  SwipeTrailStyle(
    id: 'sparkle_path',
    name: 'Sparkle Path',
    cost: 220,
    lightColor: Color(0xFF2563EB),
    darkColor: Color(0xFF38BDF8),
    secondaryColor: Color(0xFF10B981),
    isGradient: true,
    hasSparkles: true,
  ),
];

BoardPalette boardPaletteById(String id) {
  for (final p in allBoardPalettes) {
    if (p.id == id) return p;
  }
  return allBoardPalettes.first;
}

SwipeTrailStyle swipeTrailById(String id) {
  for (final t in allSwipeTrails) {
    if (t.id == id) return t;
  }
  return allSwipeTrails.first;
}
