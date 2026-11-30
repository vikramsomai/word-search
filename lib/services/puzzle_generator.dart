import 'dart:math';
import '../models/word_entry.dart';
import '../data/categories.dart';
import '../data/stages_data.dart';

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
  }) {
    final rng = Random(seed ?? (DateTime.now().microsecondsSinceEpoch + level));
    final size = sizeFor(difficulty: difficulty, level: level);
    final dirs = dirsFor(difficulty);

    final stageWords = getWordsForStage(category);
    final allWords = List<String>.from(stageWords ?? categoryWords[category] ?? categoryWords['Animals']!);
    allWords.shuffle(rng);

    final wordCount = (difficulty == 'Easy' ? 6 : difficulty == 'Medium' ? 8 : 10) + (level ~/ 4);
    final picks = allWords.take(wordCount.clamp(5, 12)).toList();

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

  static Puzzle daily() {
    final now = DateTime.now();
    final seed = int.parse(
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}');
    final cats = categoryWords.keys.toList();
    final cat = cats[seed % cats.length];
    return generate(category: cat, difficulty: 'Medium', level: 1, seed: seed);
  }
}
