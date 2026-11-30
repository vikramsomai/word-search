import 'dart:convert';
import 'package:flutter/services.dart';

class StageData {
  final int stageNumber;
  final String name;
  final String emoji;
  final Color color;

  const StageData(this.stageNumber, this.name, this.emoji, this.color);

  bool get isMilestone => stageNumber % 10 == 0;
}

const List<StageData> all100Stages = [
  StageData(1, 'Baking', '🍪', Color(0xFFE91E63)),
  StageData(2, 'Animals', '🦁', Color(0xFFF59E0B)),
  StageData(3, 'Sports', '⚽', Color(0xFF0288D1)),
  StageData(4, 'Space', '🚀', Color(0xFF8B5CF6)),
  StageData(5, 'Tropical', '🌴', Color(0xFF00796B)),
  StageData(6, 'Music', '🎸', Color(0xFF5E35B1)),
  StageData(7, 'Flowers', '🌸', Color(0xFFD81B60)),
  StageData(8, 'Weather', '⚡', Color(0xFF0097A7)),
  StageData(9, 'Candy', '🍬', Color(0xFFC2185B)),
  StageData(10, 'Gems', '💎', Color(0xFF1E88E5)),
  StageData(11, 'Coffee', '☕', Color(0xFF6D4C41)),
  StageData(12, 'Dinosaurs', '🦖', Color(0xFF388E3C)),
  StageData(13, 'Fashion', '👠', Color(0xFF8E24AA)),
  StageData(14, 'Magic', '🎩', Color(0xFF4527A0)),
  StageData(15, 'Cinema', '🍿', Color(0xFFC62828)),
  StageData(16, 'Travel', '🗺️', Color(0xFF00838F)),
  StageData(17, 'Castle', '🏰', Color(0xFF3949AB)),
  StageData(18, 'Ocean', '🐬', Color(0xFF0277BD)),
  StageData(19, 'Autumn', '🍂', Color(0xFFE65100)),
  StageData(20, 'Heroes', '🦸', Color(0xFF1565C0)),
  StageData(21, 'Wild West', '🤠', Color(0xFF8D6E63)),
  StageData(22, 'Fantasy', '🐉', Color(0xFF7E57C2)),
  StageData(23, 'Library', '📚', Color(0xFF2E7D32)),
  StageData(24, 'Comics', '💬', Color(0xFFEF6C00)),
  StageData(25, 'Medieval', '🛡️', Color(0xFF424242)),
  StageData(26, 'Jungle', '🐒', Color(0xFF2E7D32)),
  StageData(27, 'Art', '🎨', Color(0xFFAD1457)),
  StageData(28, 'Games', '🧩', Color(0xFFD32F2F)),
  StageData(29, 'Time', '⏰', Color(0xFF1976D2)),
  StageData(30, 'Monuments', '🏛️', Color(0xFF00695C)),
  StageData(31, 'Forest', '🌲', Color(0xFF1B5E20)),
  StageData(32, 'Desserts', '🍨', Color(0xFFAD1457)),
  StageData(33, 'Insects', '🦋', Color(0xFFF57F17)),
  StageData(34, 'Cars', '🏎️', Color(0xFFC62828)),
  StageData(35, 'Pirates', '🏴‍☠️', Color(0xFF37474F)),
  StageData(36, 'Robots', '🤖', Color(0xFF546E7A)),
  StageData(37, 'Fruits', '🍓', Color(0xFFE53935)),
  StageData(38, 'Amusement', '🎡', Color(0xFF8E24AA)),
  StageData(39, 'Winter', '❄️', Color(0xFF00ACC1)),
  StageData(40, 'Galaxies', '🌌', Color(0xFF4A148C)),
  StageData(41, 'Vegetables', '🥕', Color(0xFF2E7D32)),
  StageData(42, 'Boats', '⛵', Color(0xFF0277BD)),
  StageData(43, 'Camping', '⛺', Color(0xFF4E342E)),
  StageData(44, 'Aviation', '✈️', Color(0xFF1565C0)),
  StageData(45, 'Circus', '🎪', Color(0xFFD81B60)),
  StageData(46, 'Underground', '⛏️', Color(0xFF5D4037)),
  StageData(47, 'Pet Shop', '🐶', Color(0xFFE65100)),
  StageData(48, 'Bikes', '🚲', Color(0xFF00897B)),
  StageData(49, 'Detectives', '🕵️', Color(0xFF37474F)),
  StageData(50, 'Treasure', '💰', Color(0xFFF9A825)),
  StageData(51, 'Hospital', '🏥', Color(0xFFC2185B)),
  StageData(52, 'Kitchen', '🍳', Color(0xFFEF6C00)),
  StageData(53, 'Birds', '🦜', Color(0xFF2E7D32)),
  StageData(54, 'Toys', '🧸', Color(0xFF7B1FA2)),
  StageData(55, 'Jewelry', '💍', Color(0xFF1E88E5)),
  StageData(56, 'Volcanoes', '🌋', Color(0xFFD32F2F)),
  StageData(57, 'School', '🎒', Color(0xFF1565C0)),
  StageData(58, 'Garden', '🪴', Color(0xFF43A047)),
  StageData(59, 'Reptiles', '🦎', Color(0xFF558B2F)),
  StageData(60, 'Atlantis', '🔱', Color(0xFF00838F)),
  StageData(61, 'Carnival', '🎪', Color(0xFFAD1457)),
  StageData(62, 'Mythology', '⚡', Color(0xFF6A1B9A)),
  StageData(63, 'Subway', '🚇', Color(0xFF0277BD)),
  StageData(64, 'Photography', '📷', Color(0xFF455A64)),
  StageData(65, 'Bridges', '🌉', Color(0xFFC2185B)),
  StageData(66, 'Cosmetics', '💄', Color(0xFFD81B60)),
  StageData(67, 'Farming', '🚜', Color(0xFF689F38)),
  StageData(68, 'Castaways', '🏝️', Color(0xFF0097A7)),
  StageData(69, 'Monsters', '👾', Color(0xFF673AB7)),
  StageData(70, 'Cosmos', '🪐', Color(0xFF3F51B5)),
  StageData(71, 'Pottery', '🏺', Color(0xFF8D6E63)),
  StageData(72, 'Ice Cream', '🍦', Color(0xFFEC407A)),
  StageData(73, 'Archery', '🏹', Color(0xFF558B2F)),
  StageData(74, 'Stationery', '✏️', Color(0xFFF57C00)),
  StageData(75, 'Glaciers', '🏔️', Color(0xFF00ACC1)),
  StageData(76, 'Ballet', '🩰', Color(0xFFAB47BC)),
  StageData(77, 'Oasis', '🏜️', Color(0xFFFFA000)),
  StageData(78, 'Beekeeping', '🐝', Color(0xFFFBC02D)),
  StageData(79, 'Knights', '⚔️', Color(0xFF455A64)),
  StageData(80, 'Pyramids', '🐫', Color(0xFFE65100)),
  StageData(81, 'Circuits', '🔌', Color(0xFF00897B)),
  StageData(82, 'Renaissance', '📜', Color(0xFF5D4037)),
  StageData(83, 'Constellations', '✨', Color(0xFF5E35B1)),
  StageData(84, 'Chemistry', '🧪', Color(0xFF009688)),
  StageData(85, 'Geology', '🪨', Color(0xFF795548)),
  StageData(86, 'Rainforest', '🦜', Color(0xFF1B5E20)),
  StageData(87, 'Naval', '⚓', Color(0xFF0D47A1)),
  StageData(88, 'Fairy Tales', '🧚', Color(0xFFC2185B)),
  StageData(89, 'Balloons', '🎈', Color(0xFFE91E63)),
  StageData(90, 'Aurora', '🌌', Color(0xFF00B0FF)),
  StageData(91, 'Canyons', '🏜️', Color(0xFFD84315)),
  StageData(92, 'Coral Reef', '🪸', Color(0xFF00BFA5)),
  StageData(93, 'Spices', '🌶️', Color(0xFFC2185B)),
  StageData(94, 'Time Travel', '⏳', Color(0xFF651FFF)),
  StageData(95, 'Winter Sports', '🏂', Color(0xFF0091EA)),
  StageData(96, 'Lighthouses', '🚨', Color(0xFF37474F)),
  StageData(97, 'Orchestra', '🎻', Color(0xFF4A148C)),
  StageData(98, 'Constellation Legends', '⭐', Color(0xFFFF6D00)),
  StageData(99, 'Deep Abyss', '🦑', Color(0xFF004D40)),
  StageData(100, 'Grand Champion', '🏆', Color(0xFFFFD600)),
];

Map<String, List<String>> _cachedWords = {};

Future<void> loadStageWordsAsset() async {
  if (_cachedWords.isNotEmpty) return;
  try {
    final str = await rootBundle.loadString('assets/data/stages_100.json');
    final Map<String, dynamic> decoded = json.decode(str);
    _cachedWords = decoded.map((k, v) => MapEntry(k, List<String>.from(v)));
  } catch (_) {}
}

List<String>? getWordsForStage(String stageName) {
  return _cachedWords[stageName.toLowerCase()];
}
