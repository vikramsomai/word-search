import 'package:flutter/material.dart';

/// Represents a collectible chapter-milestone or daily achievement stamp.
class StampItem {
  final String id;
  final String title;
  final String category;
  final String emoji;
  final IconData icon;
  final Color color;
  final String description;
  final int stageMilestone;
  final bool isDaily;

  const StampItem({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.description,
    this.stageMilestone = 0,
    this.isDaily = false,
  });
}

/// One rank per chapter boundary (title, emoji, icon, color), in chapter order.
const List<(String, String, IconData, Color)> _chapterRanks = [
  ('Trailblazer', '🧭', Icons.explore_rounded, Color(0xFF1E88E5)),
  ('Pathfinder', '🗺️', Icons.map_rounded, Color(0xFF00695C)),
  ('Horizon Chaser', '🌅', Icons.wb_twilight_rounded, Color(0xFFE65100)),
  ('Summit Seeker', '⛰️', Icons.terrain_rounded, Color(0xFF4A148C)),
  ('Quarter Legend', '🏅', Icons.military_tech_rounded, Color(0xFFF9A825)),
  ('Wayfarer Elite', '🎒', Icons.backpack_rounded, Color(0xFF00838F)),
  ('Compass Master', '🧭', Icons.navigation_rounded, Color(0xFF3F51B5)),
  ('Deep Voyager', '🔱', Icons.anchor_rounded, Color(0xFF006064)),
  ('Star Navigator', '🪐', Icons.public_rounded, Color(0xFF512DA8)),
  ('Halfway Champion', '🏆', Icons.emoji_events_rounded, Color(0xFFFFD600)),
  ('Desert Pharaoh', '🐫', Icons.wb_sunny_rounded, Color(0xFFBF360C)),
  ('Aurora Seeker', '✨', Icons.auto_awesome_rounded, Color(0xFF00B0FF)),
  ('Globe Trotter', '🌍', Icons.language_rounded, Color(0xFF2E7D32)),
  ('Vanguard Scout', '🛡️', Icons.shield_rounded, Color(0xFF455A64)),
  ('Grand Cartographer', '📜', Icons.article_rounded, Color(0xFF6D4C41)),
  ('Odyssey Pioneer', '🚀', Icons.rocket_launch_rounded, Color(0xFF8B5CF6)),
  ('Twilight Ranger', '🌌', Icons.nights_stay_rounded, Color(0xFF283593)),
  ('Legacy Wanderer', '🏺', Icons.account_balance_rounded, Color(0xFF8D6E63)),
  ('Eternal Pilgrim', '🕯️', Icons.local_fire_department_rounded, Color(0xFF37474F)),
  ('Grand Champion', '👑', Icons.workspace_premium_rounded, Color(0xFFFFD600)),
];

/// Catalog of all 21 collectible stamps (20 chapter milestones, one every
/// 50 stages through Stage 1,000 + the Daily Challenge stamp).
final List<StampItem> allStamps = [
  for (int chapter = 1; chapter <= 20; chapter++)
    StampItem(
      id: 'milestone_${chapter * 50}',
      title: _chapterRanks[chapter - 1].$1,
      category: 'Chapter $chapter',
      emoji: _chapterRanks[chapter - 1].$2,
      icon: _chapterRanks[chapter - 1].$3,
      color: _chapterRanks[chapter - 1].$4,
      description: chapter == 20
          ? 'Completed all 1,000 Stages and achieved ultimate Word Hunter glory.'
          : 'Completed Chapter $chapter (Stages ${(chapter - 1) * 50 + 1}-${chapter * 50}) of your word-search journey.',
      stageMilestone: chapter * 50,
    ),
  const StampItem(
    id: 'daily_champion',
    title: 'Daily Scholar',
    category: 'Daily Challenge',
    emoji: '📅',
    icon: Icons.calendar_today_rounded,
    color: Color(0xFF00C853),
    description: 'Mastered today’s Daily Challenge with keen puzzle intellect.',
    isDaily: true,
  ),
];
