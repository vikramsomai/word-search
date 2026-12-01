import 'package:flutter/material.dart';
import 'stages_data.dart';

/// Core numeric model for the 1,000-stage / 20-30-level-per-stage structure.
/// Stages 1-20 have 20 levels, 21-100 have 25, 101-1000 have 30.
const int totalStages = 1000;
const int totalChapters = 20;
const int stagesPerChapter = 50;

int levelsInStage(int stage) {
  if (stage <= 20) return 20;
  if (stage <= 100) return 25;
  return 30;
}

bool isBossLevel(int stage, int level) => level == levelsInStage(stage);

int chapterForStage(int stage) => ((stage - 1) ~/ stagesPerChapter) + 1;

class StageRange {
  final int start;
  final int end;
  const StageRange(this.start, this.end);
}

StageRange chapterStageRange(int chapter) =>
    StageRange((chapter - 1) * stagesPerChapter + 1, chapter * stagesPerChapter);

/// Roman-numeral tier suffix shown once the 100-theme pool cycles back to
/// its start (stage 101 reuses theme 1 as "<Name> II", stage 201 as "<Name>
/// III", and so on up to stage 1000 / tier IX).
const List<String> _tierSuffixes = [
  '', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X',
];

/// Resolved theme + level-count info for a single stage. [themeName] is the
/// base pool name used to look up its word bank (`getWordsForStage`);
/// [displayName] is what the UI shows, including the tier suffix.
class StageInfo {
  final int stageNumber;
  final String themeName;
  final String displayName;
  final String emoji;
  final Color color;
  final int levelsCount;
  final int tier;

  const StageInfo({
    required this.stageNumber,
    required this.themeName,
    required this.displayName,
    required this.emoji,
    required this.color,
    required this.levelsCount,
    required this.tier,
  });
}

StageInfo stageInfoFor(int stageNumber) {
  final stage = stageNumber.clamp(1, totalStages);
  final poolSize = all100Stages.length;
  final poolIdx = (stage - 1) % poolSize;
  final tier = (stage - 1) ~/ poolSize;
  final base = all100Stages[poolIdx];
  final suffix = tier < _tierSuffixes.length ? _tierSuffixes[tier] : '$tier';
  final displayName = suffix.isEmpty ? base.name : '${base.name} $suffix';

  return StageInfo(
    stageNumber: stage,
    themeName: base.name,
    displayName: displayName,
    emoji: base.emoji,
    color: base.color,
    levelsCount: levelsInStage(stage),
    tier: tier,
  );
}
