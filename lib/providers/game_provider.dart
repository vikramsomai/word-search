import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/word_entry.dart';
import '../services/puzzle_generator.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';

class GameProvider extends ChangeNotifier {
  final StorageService storage = StorageService();
  final SoundService sound = SoundService();

  Puzzle? puzzle;
  String difficulty = 'Easy';
  String category = 'Animals';
  int level = 1;
  Set<String> foundWords = {};
  List<int> selected = [];
  int coins = 100;
  int hints = 3;
  String? lastFound;
  bool daily = false;
  bool isDarkTheme = true;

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
    level = await storage.getCategoryLevel(category);
    dailyStreak = await storage.getDailyStreak();
    isDarkTheme = await storage.getDarkTheme();

    final todayStr = _todayDateStr();
    final lastDaily = await storage.getDailyCompletedDate();
    isDailyCompletedToday = (lastDaily == todayStr);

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

  Future<void> newPuzzle({String? cat, String? diff, bool dailyMode = false}) async {
    category = cat ?? category;
    difficulty = diff ?? difficulty;
    daily = dailyMode;

    if (!dailyMode) {
      level = await storage.getCategoryLevel(category);
    } else {
      level = 1;
    }

    if (dailyMode) {
      puzzle = PuzzleGenerator.daily();
    } else {
      puzzle = PuzzleGenerator.generate(
        category: category,
        difficulty: difficulty,
        level: level,
      );
    }

    foundWords.clear();
    selected.clear();
    lastFound = null;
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

    selected.clear();
    notifyListeners();
    return false;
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
    }

    sound.playLevelWin();
    notifyListeners();
  }

  Future<void> nextLevel() async {
    if (!daily) {
      level += 1;
      await storage.setCategoryLevel(category, level);
    }
    newPuzzle(cat: category, diff: difficulty, dailyMode: daily);
  }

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
    _hintTimer = Timer(const Duration(seconds: 4), () {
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
