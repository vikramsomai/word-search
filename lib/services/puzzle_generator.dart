import 'dart:math';
import '../models/word_entry.dart';
import '../data/categories.dart';
import '../data/stages_data.dart';
import '../data/stage_catalog.dart';

class PuzzleGenerator {
  static const _dirsEasy = [[0, 1], [1, 0]];
  static const _dirsMedium = [[0, 1], [1, 0], [1, 1], [-1, 1]];
  static const _dirsHard = [
    [0, 1], [1, 0], [1, 1], [-1, 1],
    [0, -1], [-1, 0], [-1, -1], [1, -1]
  ];

  static int sizeFor({required String difficulty, int level = 1}) {
    if (difficulty == 'Easy') {
      return level > 3 ? 9 : 8;
    } else if (difficulty == 'Medium') {
      return level > 5 ? 11 : 10;
    } else {
      return 12;
    }
  }

  static List<List<int>> dirsFor(String diff) =>
      diff == 'Easy' ? _dirsEasy : diff == 'Medium' ? _dirsMedium : _dirsHard;

  static Puzzle generate({
    required String category,
    required String difficulty,
    int level = 1,
    int? seed,
    int? sizeOverride,
    List<List<int>>? dirsOverride,
    int? wordCountOverride,
  }) {
    final rng = Random(seed ?? (DateTime.now().microsecondsSinceEpoch + level));
    final size = sizeOverride ?? sizeFor(difficulty: difficulty, level: level);
    final dirs = dirsOverride ?? dirsFor(difficulty);

    final stageWords = getWordsForStage(category);
    // De-duplicate (found words are tracked by text, so a word placed twice
    // could never be fully completed) and drop words that can't fit the grid.
    final allWords = (stageWords ?? categoryWords[category] ?? categoryWords['Animals']!)
        .map((w) => w.toUpperCase())
        .where((w) => w.length <= size)
        .toSet()
        .toList();
    allWords.shuffle(rng);

    final wordCount = wordCountOverride ??
        ((difficulty == 'Easy' ? 6 : difficulty == 'Medium' ? 8 : 10) + (level ~/ 4));
    final picks = allWords.take(wordCount.clamp(5, 14)).toList();

    final grid = List<String>.filled(size * size, '');
    final placed = <PlacedWord>[];

    for (final w in picks) {
      bool ok = false;
      for (int attempt = 0; attempt < 250 && !ok; attempt++) {
        final d = dirs[rng.nextInt(dirs.length)];
        final r = rng.nextInt(size);
        final c = rng.nextInt(size);
        final endR = r + d[0] * (w.length - 1);
        final endC = c + d[1] * (w.length - 1);
        if (endR < 0 || endR >= size || endC < 0 || endC >= size) continue;

        bool conflict = false;
        final idxs = <int>[];
        for (int i = 0; i < w.length; i++) {
          final rr = r + d[0] * i, cc = c + d[1] * i;
          final cell = grid[rr * size + cc];
          if (cell.isNotEmpty && cell != w[i]) {
            conflict = true;
            break;
          }
          idxs.add(rr * size + cc);
        }
        if (conflict) continue;

        for (int i = 0; i < w.length; i++) {
          grid[idxs[i]] = w[i];
        }
        placed.add(PlacedWord(
          word: w,
          startRow: r,
          startCol: c,
          dRow: d[0],
          dCol: d[1],
          indices: idxs,
        ));
        ok = true;
      }
    }

    for (int i = 0; i < grid.length; i++) {
      if (grid[i].isEmpty) {
        grid[i] = String.fromCharCode(65 + rng.nextInt(26));
      }
    }

    return Puzzle(
      size: size,
      grid: grid,
      words: placed,
      wordList: placed.map((p) => p.word).toList(),
    );
  }

  /// Deterministically generates the puzzle for a given (stage, level) pair
  /// in the 1,000-stage structure. Grid size, direction set, and word count
  /// scale smoothly across each stage's levels within three difficulty
  /// tiers, with a bump on the stage's final (boss) level.
  static Puzzle generateForStage({required int stage, required int level}) {
    final info = stageInfoFor(stage);
    final total = info.levelsCount;
    final progress = total > 1 ? ((level - 1) / (total - 1)).clamp(0.0, 1.0) : 0.0;
    final boss = isBossLevel(stage, level);

    late int size;
    late List<List<int>> dirs;
    late int wordCount;
    late String difficulty;

    if (stage <= 20) {
      difficulty = 'Easy';
      size = 6 + (progress * 2).round(); // 6..8
      dirs = _dirsEasy;
      wordCount = 5 + (progress * 2).round(); // 5..7
    } else if (stage <= 100) {
      difficulty = 'Medium';
      size = 8 + (progress * 3).round(); // 8..11
      dirs = _dirsMedium;
      wordCount = 7 + (progress * 3).round(); // 7..10
    } else {
      difficulty = 'Hard';
      size = (9 + progress).round().clamp(9, 10); // 9..10
      dirs = _dirsHard;
      wordCount = 9 + (progress * 3).round(); // 9..12
    }

    if (boss) {
      size += 1;
      wordCount += 2;
    }

    return generate(
      category: info.themeName,
      difficulty: difficulty,
      level: level,
      seed: stage * 100000 + level * 7919,
      sizeOverride: size,
      dirsOverride: dirs,
      wordCountOverride: wordCount,
    );
  }

  static Puzzle daily() {
    final now = DateTime.now();
    final seed = int.parse(
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}');
    final cats = categoryWords.keys.toList();
    final cat = cats[seed % cats.length];
    return generate(category: cat, difficulty: 'Medium', level: 1, seed: seed);
  }
}
