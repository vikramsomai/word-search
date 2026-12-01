import 'package:flutter/material.dart';
import 'stage_catalog.dart';

/// A Chapter groups 50 consecutive stages into a journey waypoint on the
/// stage map. Chapters deliberately use a neutral map/journey identity
/// rather than borrowing one contained stage's theme (e.g. "Baking" or
/// "Sports") as a cover, since each chapter spans 50 stages with many
/// different themes. Each chapter's completion milestone reuses the
/// `milestone_<N>` collectible stamp (see stamp_item.dart) as its postcard.
class ChapterData {
  final int chapterNumber;
  final String title;
  final IconData icon;
  final Color color;
  final int startStage;
  final int endStage;

  const ChapterData({
    required this.chapterNumber,
    required this.title,
    required this.icon,
    required this.color,
    required this.startStage,
    required this.endStage,
  });

  String get stampId => 'milestone_$endStage';
  String get stageRangeLabel => 'Stages $startStage-$endStage';
}

const List<String> _chapterTitles = [
  'First Steps', 'Open Trail', 'Winding Path', 'Rolling Hills', 'River Crossing',
  'Forest Edge', 'Mountain Pass', 'Hidden Valley', 'Misty Ridge', 'Halfway Camp',
  'Desert Crossing', 'Northern Lights', 'Coastal Road', 'Old Frontier', 'Ancient Ruins',
  'Starlit Trail', 'Twilight Reach', 'Forgotten Realm', 'Final Ascent', 'Journey\'s End',
];

const List<Color> _chapterColors = [
  Color(0xFF1E88E5), Color(0xFF00897B), Color(0xFF7CB342), Color(0xFF8D6E63), Color(0xFF0288D1),
  Color(0xFF2E7D32), Color(0xFF5E35B1), Color(0xFF6D4C41), Color(0xFF546E7A), Color(0xFFF9A825),
  Color(0xFFE65100), Color(0xFF00B0FF), Color(0xFF00695C), Color(0xFF8E24AA), Color(0xFF5D4037),
  Color(0xFF3F51B5), Color(0xFF283593), Color(0xFF4A148C), Color(0xFFC62828), Color(0xFFFFD600),
];

/// One distinct, journey-themed icon per chapter (not tied to any single
/// contained stage's theme, see class doc above) — e.g. a compass for the
/// open trail, a route icon for the winding path, terrain for rolling hills.
const List<IconData> _chapterIcons = [
  Icons.directions_walk_rounded, // First Steps
  Icons.explore_rounded, // Open Trail
  Icons.alt_route_rounded, // Winding Path
  Icons.terrain_rounded, // Rolling Hills
  Icons.waves_rounded, // River Crossing
  Icons.park_rounded, // Forest Edge
  Icons.landscape_rounded, // Mountain Pass
  Icons.visibility_off_rounded, // Hidden Valley
  Icons.cloud_rounded, // Misty Ridge
  Icons.cabin_rounded, // Halfway Camp
  Icons.wb_sunny_rounded, // Desert Crossing
  Icons.nightlight_rounded, // Northern Lights
  Icons.beach_access_rounded, // Coastal Road
  Icons.map_rounded, // Old Frontier
  Icons.account_balance_rounded, // Ancient Ruins
  Icons.auto_awesome_rounded, // Starlit Trail
  Icons.wb_twilight_rounded, // Twilight Reach
  Icons.castle_rounded, // Forgotten Realm
  Icons.hiking_rounded, // Final Ascent
  Icons.flag_circle_rounded, // Journey's End
];

final List<ChapterData> allChapters = [
  for (int chapter = 1; chapter <= totalChapters; chapter++)
    ChapterData(
      chapterNumber: chapter,
      title: _chapterTitles[chapter - 1],
      icon: _chapterIcons[chapter - 1],
      color: _chapterColors[chapter - 1],
      startStage: chapterStageRange(chapter).start,
      endStage: chapterStageRange(chapter).end,
    ),
];

/// Returns the chapter (1-20) that contains [stageNumber].
ChapterData chapterForStageData(int stageNumber) =>
    allChapters[chapterForStage(stageNumber) - 1];
