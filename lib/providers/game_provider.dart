import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/stages_data.dart';
import '../models/word_entry.dart';
import '../services/puzzle_generator.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';

class GameProvider extends ChangeNotifier {
  final StorageService storage = StorageService();
  final SoundService sound = SoundService();

  Puzzle? puzzle;
  String difficulty = 'Easy';
  String category = 'Baking';
  int level = 1;
  int currentStage = 1;
  int unlockedStage = 1;

  Set<String> foundWords = {};
  List<int> selected = [];
  int coins = 100;
  int hints = 3;
  String? lastFound;
  bool daily = false;
  bool isDarkTheme = true;

  // Extra Words system
  int extraWordsCount = 0;
  Set<String> extraWordsFound = {};
  String? lastFoundExtraWord;

  // Timer & Scoring
  int elapsedSeconds = 0;
  int get timeLeft => elapsedSeconds;
  Timer? _timer;
  int hintsUsedInPuzzle = 0;
  int starsEarned = 0;

  // Daily Streak
  int dailyStreak = 0;
  bool isDailyCompletedToday = false;

  // Active Hint Indicator
  int? highlightedHintIndex;
  Timer? _hintTimer;

  // Color mapping for found words (consistent vibrant pastel colors)
  static const List<Color> wordColors = [
    Color(0xFFFF6B6B), // Coral Red
    Color(0xFF4ECDC4), // Turquoise
    Color(0xFFFFD166), // Warm Yellow
    Color(0xFF6B5B95), // Purple
    Color(0xFF88D49E), // Mint Green
    Color(0xFF1A936F), // Deep Sea
    Color(0xFFF38181), // Soft Pink
    Color(0xFF3B82F6), // Blue
    Color(0xFFF97316), // Orange
    Color(0xFF10B981), // Emerald
  ];

  Color getColorForWord(String word) {
    if (puzzle == null) return wordColors[0];
    final idx = puzzle!.wordList.indexOf(word);
    return wordColors[(idx >= 0 ? idx : 0) % wordColors.length];
  }

  Future<void> load() async {
    coins = await storage.getCoins();
    hints = await storage.getHints();
    sound.isMuted = await storage.getSoundMuted();
    unlockedStage = await storage.getMaxUnlockedStage();
    currentStage = unlockedStage.clamp(1, 100);
    extraWordsCount = await storage.getExtraWordsCount();
    isDarkTheme = await storage.getDarkTheme();

    final todayStr = _todayDateStr();
    final lastDaily = await storage.getDailyCompletedDate();
    isDailyCompletedToday = (lastDaily == todayStr);

    // Load initial puzzle for current stage
    await loadStage(currentStage);

    notifyListeners();
  }

  String _todayDateStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void toggleSound() {
    sound.toggleMute();
    storage.setSoundMuted(sound.isMuted);
    notifyListeners();
  }

  void setDarkTheme(bool val) {
    if (isDarkTheme == val) return;
    isDarkTheme = val;
    storage.setDarkTheme(val);
    notifyListeners();
  }

  void addCoins(int amount) {
    coins += amount;
    storage.setCoins(coins);
    sound.playWordFound();
    notifyListeners();
  }

  /// Load a specific stage directly (1 to 100)
  Future<void> loadStage(int stageNumber, {bool dailyMode = false}) async {
    daily = dailyMode;
    if (dailyMode) {
      currentStage = 1;
      level = 1;
      category = 'Daily Challenge';
      puzzle = PuzzleGenerator.daily();
    } else {
      currentStage = stageNumber.clamp(1, 100);
      level = currentStage;
      final st = all100Stages[(currentStage - 1).clamp(0, all100Stages.length - 1)];
      category = st.name;
      puzzle = PuzzleGenerator.generate(
        category: category,
        difficulty: difficulty,
        level: currentStage,
      );
    }

    foundWords.clear();
    selected.clear();
    extraWordsFound.clear();
    lastFound = null;
    lastFoundExtraWord = null;
    elapsedSeconds = 0;
    hintsUsedInPuzzle = 0;
    starsEarned = 0;
    highlightedHintIndex = null;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      elapsedSeconds++;
      notifyListeners();
    });

    notifyListeners();
  }

  Future<void> newPuzzle({String? cat, String? diff, bool dailyMode = false}) async {
    if (dailyMode) {
      await loadStage(1, dailyMode: true);
      return;
    }

    if (cat != null) {
      final idx = all100Stages.indexWhere(
        (s) => s.name.toLowerCase() == cat.toLowerCase(),
      );
      if (idx != -1) {
        await loadStage(idx + 1);
        return;
      }
    }

    await loadStage(currentStage);
  }

  void selectCell(int idx) {
    if (selected.contains(idx)) return;
    selected.add(idx);
    sound.playNote(selected.length);
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void updateSelection(List<int> cells) {
    if (cells.length != selected.length ||
        (cells.isNotEmpty && cells.last != (selected.isNotEmpty ? selected.last : -1))) {
      sound.playNote(cells.length);
      HapticFeedback.selectionClick();
    }
    selected = List<int>.from(cells);
    notifyListeners();
  }

  void clearSelection() {
    selected.clear();
    notifyListeners();
  }

  bool checkSelection() {
    final p = puzzle;
    if (p == null) return false;
    final sel = selected.toSet();

    // 1. Check if selection matches a target word
    for (final w in p.words) {
      if (foundWords.contains(w.word)) continue;

      final wset = w.indices.toSet();
      if (wset.length == sel.length && wset.containsAll(sel)) {
        foundWords.add(w.word);
        lastFound = w.word;
        HapticFeedback.mediumImpact();
        sound.playWordFound();

        coins += 5;
        storage.setCoins(coins);
        selected.clear();

        if (allFound) {
          _handleLevelVictory();
        }

        notifyListeners();
        return true;
      }
    }

    // 2. Check for Extra Words (valid word outside target list)
    final wordSpelled = _getSpelledWord();
    if (wordSpelled.length >= 3 && !foundWords.contains(wordSpelled) && !extraWordsFound.contains(wordSpelled)) {
      final stageWords = getWordsForStage(category);
      if (stageWords != null && stageWords.contains(wordSpelled)) {
        extraWordsFound.add(wordSpelled);
        extraWordsCount++;
        storage.setExtraWordsCount(extraWordsCount);
        lastFoundExtraWord = wordSpelled;

        // Reward every 5 extra words
        if (extraWordsCount % 5 == 0) {
          coins += 25;
          storage.setCoins(coins);
        }

        HapticFeedback.lightImpact();
        sound.playHint();
        selected.clear();
        notifyListeners();
        return true;
      }
    }

    selected.clear();
    notifyListeners();
    return false;
  }

  String _getSpelledWord() {
    if (puzzle == null || selected.isEmpty) return '';
    final buffer = StringBuffer();
    for (final idx in selected) {
      if (idx >= 0 && idx < puzzle!.grid.length) {
        buffer.write(puzzle!.grid[idx]);
      }
    }
    return buffer.toString().toUpperCase();
  }

  void _handleLevelVictory() async {
    _timer?.cancel();

    // Star calculation
    if (elapsedSeconds <= 45 && hintsUsedInPuzzle == 0) {
      starsEarned = 3;
    } else if (elapsedSeconds <= 90 && hintsUsedInPuzzle <= 1) {
      starsEarned = 2;
    } else {
      starsEarned = 1;
    }

    if (daily) {
      coins += 50;
      await storage.setCoins(coins);
      isDailyCompletedToday = true;
      dailyStreak += 1;
      await storage.setDailyStreak(dailyStreak);
      await storage.setDailyCompletedDate(_todayDateStr());
    } else {
      coins += 25;
      await storage.setCoins(coins);
      await storage.setStars(category, level, starsEarned);

      // Unlock next stage (1 to 100)
      if (currentStage < 100) {
        final nextStageNum = currentStage + 1;
        if (nextStageNum > unlockedStage) {
          unlockedStage = nextStageNum;
          await storage.setMaxUnlockedStage(unlockedStage);
        }
      }
    }

    sound.playLevelWin();
    notifyListeners();
  }

  /// Advances directly to the next stage (Stages 1 to 100)
  Future<void> nextStage() async {
    if (daily) {
      await loadStage(1, dailyMode: true);
      return;
    }

    if (currentStage < 100) {
      final nextStageNum = currentStage + 1;
      if (nextStageNum > unlockedStage) {
        unlockedStage = nextStageNum;
        await storage.setMaxUnlockedStage(unlockedStage);
      }
      await loadStage(nextStageNum);
    }
  }

  Future<void> nextLevel() async => nextStage();

  Future<bool> hint() async {
    if (hints <= 0 && coins < 10) return false;
    final p = puzzle;
    if (p == null) return false;

    // Find first un-found word
    PlacedWord? target;
    for (final w in p.words) {
      if (!foundWords.contains(w.word)) {
        target = w;
        break;
      }
    }
    if (target == null) return false;

    if (hints > 0) {
      hints--;
      await storage.setHints(hints);
    } else {
      coins -= 10;
      await storage.setCoins(coins);
    }

    hintsUsedInPuzzle++;
    highlightedHintIndex = target.indices.first;
    sound.playHint();
    HapticFeedback.heavyImpact();

    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 5), () {
      highlightedHintIndex = null;
      notifyListeners();
    });

    notifyListeners();
    return true;
  }

  bool get allFound =>
      puzzle != null && puzzle!.words.isNotEmpty && foundWords.length == puzzle!.words.length;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _hintTimer?.cancel();
    super.dispose();
  }
}
