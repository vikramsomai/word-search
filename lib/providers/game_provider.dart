import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import '../data/customization_catalog.dart';
import '../data/stage_catalog.dart';
import '../data/stages_data.dart';
import '../models/stamp_item.dart';
import '../models/word_entry.dart';
import '../services/puzzle_generator.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';

/// Central state manager for Word Search gameplay, stage/level progression,
/// combo multipliers, riddle clues, coin economy, hints, stamps, and bonus words.
class GameProvider extends ChangeNotifier {
  final StorageService storage = StorageService();
  final SoundService sound = SoundService();

  Puzzle? puzzle;
  String difficulty = 'Easy';
  String category = 'Baking';
  /// The board currently on screen (may be a replayed older level, or the
  /// Daily Challenge, which uses 1/1).
  int currentStage = 1;
  int currentLevel = 1;
  int unlockedStage = 1;

  /// The player's saved progression frontier: the next unplayed level.
  /// Only ever moves forward. Home's Play button and the level-select
  /// unlock logic read these, never [currentStage]/[currentLevel].
  int progressStage = 1;
  int progressLevel = 1;

  /// True once the final level of Stage 1,000 has been cleared; from then
  /// on `currentStage` stays pinned at 1,000 and `currentLevel` counts up
  /// indefinitely using the same seeded-generation formula.
  bool isEndless = false;

  StageInfo get stageInfo => stageInfoFor(currentStage);
  int get levelsInCurrentStage => levelsInStage(currentStage);
  bool get isBossLevelNow => isBossLevel(currentStage, currentLevel);

  Set<String> foundWords = {};
  List<int> selected = [];
  int coins = 100;
  int hints = 3;
  static const int hintCost = 50; // Standardized hint coin cost

  String? lastFound;
  bool daily = false;
  bool isDarkTheme = true;
  bool hapticsEnabled = true;

  // Extra Words system (in-stage tracking + lifetime total)
  int extraWordsCount = 0;
  Set<String> extraWordsFound = {};
  Set<String> extraWordsFoundInStage = {};
  String? lastFoundExtraWord;

  // Combo Streak & Multiplier System (25-second window)
  int comboStreak = 0;
  DateTime? lastWordFoundTime;
  int comboRemainingSeconds = 0;
  Timer? _comboCountdownTimer;

  // Clue / Riddle Mode
  bool isRiddleMode = false;

  // Collectible Stamps System
  Set<String> unlockedStamps = {};
  StampItem? newlyUnlockedStamp;

  // Chapter Completion Chest: base coins already granted when a chapter's
  // 50th stage (newlyUnlockedStamp) is reached; 0 means no chest is pending.
  int chapterChestCoins = 0;

  // Coins paid out for completing the current level (daily/boss/normal);
  // the "2X COINS" rewarded ad doubles exactly this amount.
  int levelRewardCoins = 0;

  // Whether this win's 2X COINS / 2X CHEST ads were already claimed. Kept
  // here (not in the dialog) so reopening the dialog can't claim them again.
  bool levelRewardAdClaimed = false;
  bool chestAdClaimed = false;

  // Timer & Scoring
  int elapsedSeconds = 0;
  int get timeLeft => elapsedSeconds;
  Timer? _timer;
  int hintsUsedInPuzzle = 0;
  int starsEarned = 0;

  // Daily Challenge
  int dailyStreak = 0;
  bool isDailyCompletedToday = false;
  int dailyStreakBonusCoins = 0;
  bool hasRequestedReview = false;

  // Board Palette & Swipe Trail Customization
  Set<String> unlockedBoardPalettes = {'classic'};
  String selectedBoardPaletteId = 'classic';
  Set<String> unlockedSwipeTrails = {'capsule'};
  String selectedSwipeTrailId = 'capsule';

  BoardPalette get activeBoardPalette => boardPaletteById(selectedBoardPaletteId);
  SwipeTrailStyle get activeSwipeTrail => swipeTrailById(selectedSwipeTrailId);

  String get dailyStreakMilestoneLabel {
    if (dailyStreak <= 0) return '';
    if (dailyStreak % 7 == 0) return '$dailyStreak-Day Streak Milestone';
    if (dailyStreak % 3 == 0) return '$dailyStreak-Day Streak Milestone';
    return '';
  }

  // Active Hint Indicator
  int? highlightedHintIndex;
  Timer? _hintTimer;

  Color getColorForWord(String word) {
    final paletteColors = activeBoardPalette.wordColors;
    if (puzzle == null) return paletteColors[0];
    final idx = puzzle!.wordList.indexOf(word);
    return paletteColors[(idx >= 0 ? idx : 0) % paletteColors.length];
  }

  /// Initialize state from persistent storage
  Future<void> load() async {
    await storage.migrateToStageV2();

    coins = await storage.getCoins();
    hints = await storage.getHints();
    sound.isMuted = await storage.getSoundMuted();
    sound.isBgmEnabled = await storage.getMusicEnabled();
    unlockedStage = await storage.getMaxUnlockedStage();
    currentStage = (await storage.getCurrentStage()).clamp(1, totalStages);
    final savedLevel = await storage.getCurrentLevel();
    isEndless = currentStage >= totalStages && savedLevel > levelsInStage(totalStages);
    currentLevel = isEndless ? savedLevel : savedLevel.clamp(1, levelsInStage(currentStage));
    progressStage = currentStage;
    progressLevel = currentLevel;

    // Repair saves damaged by an older bug where the Daily Challenge reset
    // the saved position to Stage 1 even though later stages were unlocked.
    if (!isEndless && progressStage < unlockedStage) {
      final stage = unlockedStage.clamp(1, totalStages);
      var level = 1;
      while (level < levelsInStage(stage) && await storage.getStars(stage, level) > 0) {
        level++;
      }
      progressStage = currentStage = stage;
      progressLevel = currentLevel = level;
      await storage.setCurrentStage(stage);
      await storage.setCurrentLevel(level);
    }
    extraWordsCount = await storage.getExtraWordsCount();
    isDarkTheme = await storage.getDarkTheme();
    hapticsEnabled = await storage.getHapticsEnabled();
    isRiddleMode = await storage.getRiddleMode();
    unlockedStamps = await storage.getUnlockedStamps();
    unlockedBoardPalettes = await storage.getUnlockedBoardPalettes();
    selectedBoardPaletteId = await storage.getSelectedBoardPalette();
    if (!unlockedBoardPalettes.contains(selectedBoardPaletteId)) {
      selectedBoardPaletteId = 'classic';
    }
    unlockedSwipeTrails = await storage.getUnlockedSwipeTrails();
    selectedSwipeTrailId = await storage.getSelectedSwipeTrail();
    if (!unlockedSwipeTrails.contains(selectedSwipeTrailId)) {
      selectedSwipeTrailId = 'capsule';
    }
    hasRequestedReview = await storage.getHasRequestedReview();

    final todayStr = _todayDateStr();
    final lastDaily = await storage.getDailyCompletedDate();
    isDailyCompletedToday = (lastDaily == todayStr);
    dailyStreak = await storage.getDailyStreak();
    // A streak survives only if the last daily was today or yesterday.
    final yesterdayStr = _dateStr(DateTime.now().subtract(const Duration(days: 1)));
    if (lastDaily != todayStr && lastDaily != yesterdayStr && dailyStreak != 0) {
      dailyStreak = 0;
      await storage.setDailyStreak(0);
    }

    await loadLevel(currentStage, currentLevel);
    notifyListeners();
  }

  String _todayDateStr() => _dateStr(DateTime.now());

  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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

  void toggleRiddleMode() {
    isRiddleMode = !isRiddleMode;
    storage.setRiddleMode(isRiddleMode);
    notifyListeners();
  }

  void toggleHaptics() {
    hapticsEnabled = !hapticsEnabled;
    storage.setHapticsEnabled(hapticsEnabled);
    notifyListeners();
  }

  /// Fires haptic feedback only when the player has haptics enabled.
  void _haptic(void Function() feedback) {
    if (hapticsEnabled) feedback();
  }

  void addCoins(int amount) {
    coins += amount;
    storage.setCoins(coins);
    sound.playCoin();
    notifyListeners();
  }

  /// Equips an unlocked board palette or purchases and equips it using coins.
  Future<bool> selectOrBuyBoardPalette(String id) async {
    final palette = boardPaletteById(id);
    if (unlockedBoardPalettes.contains(palette.id)) {
      selectedBoardPaletteId = palette.id;
      await storage.setSelectedBoardPalette(palette.id);
      sound.playButtonTap();
      notifyListeners();
      return true;
    }
    if (coins < palette.cost) return false;
    coins -= palette.cost;
    unlockedBoardPalettes = {...unlockedBoardPalettes, palette.id};
    selectedBoardPaletteId = palette.id;
    await storage.setCoins(coins);
    await storage.unlockBoardPalette(palette.id);
    await storage.setSelectedBoardPalette(palette.id);
    sound.playCoin();
    notifyListeners();
    return true;
  }

  /// Equips an unlocked swipe trail or purchases and equips it using coins.
  Future<bool> selectOrBuySwipeTrail(String id) async {
    final trail = swipeTrailById(id);
    if (unlockedSwipeTrails.contains(trail.id)) {
      selectedSwipeTrailId = trail.id;
      await storage.setSelectedSwipeTrail(trail.id);
      sound.playButtonTap();
      notifyListeners();
      return true;
    }
    if (coins < trail.cost) return false;
    coins -= trail.cost;
    unlockedSwipeTrails = {...unlockedSwipeTrails, trail.id};
    selectedSwipeTrailId = trail.id;
    await storage.setCoins(coins);
    await storage.unlockSwipeTrail(trail.id);
    await storage.setSelectedSwipeTrail(trail.id);
    sound.playCoin();
    notifyListeners();
    return true;
  }

  /// Shared puzzle/session state reset used whenever a new board is loaded.
  void _resetPuzzleState() {
    foundWords.clear();
    selected.clear();
    extraWordsFound.clear();
    extraWordsFoundInStage.clear();
    lastFound = null;
    lastFoundExtraWord = null;
    newlyUnlockedStamp = null;
    chapterChestCoins = 0;
    levelRewardCoins = 0;
    dailyStreakBonusCoins = 0;
    levelRewardAdClaimed = false;
    chestAdClaimed = false;
    elapsedSeconds = 0;
    hintsUsedInPuzzle = 0;
    starsEarned = 0;
    highlightedHintIndex = null;
    _resetCombo(notify: false);

    _timer?.cancel();
    _timer = null;
    resumeTimer();
  }

  /// True while GameScreen is on screen. The clocks only run then, so they
  /// don't tick (and rebuild Home every second) while the player is on Home.
  bool gameScreenActive = false;

  /// True while the Pause dialog is open, so returning from the background
  /// doesn't restart the clock behind the dialog.
  bool userPaused = false;

  /// Stops the puzzle clock and freezes the combo countdown (Pause dialog,
  /// app backgrounded, or GameScreen closed).
  void pauseTimer() {
    _timer?.cancel();
    _timer = null;
    _comboCountdownTimer?.cancel();
    _comboCountdownTimer = null;
  }

  /// Restarts the puzzle clock (and any frozen combo countdown). No-op if
  /// already running, off the game screen, paused by the player, or solved.
  void resumeTimer() {
    if (_timer != null || puzzle == null || allFound) return;
    if (!gameScreenActive || userPaused) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      elapsedSeconds++;
      notifyListeners();
    });
    if (comboStreak > 0 && comboRemainingSeconds > 0 && _comboCountdownTimer == null) {
      _runComboCountdown();
    }
  }

  /// Load a specific (stage, level) pair from the 1,000-stage structure.
  /// Resets the board cleanly: new grid, found words/selection/riddle
  /// reveals/hints/timers all reset, without returning to Home.
  Future<void> loadLevel(int stage, int level, {bool dailyMode = false}) async {
    daily = dailyMode;
    if (dailyMode) {
      currentStage = 1;
      currentLevel = 1;
      category = 'Daily Challenge';
      puzzle = PuzzleGenerator.daily();
    } else {
      currentStage = stage.clamp(1, totalStages);
      final endlessHere = isEndless && currentStage == totalStages;
      currentLevel = endlessHere ? level.clamp(1, 1000000) : level.clamp(1, levelsInStage(currentStage));
      category = stageInfoFor(currentStage).themeName;
      puzzle = PuzzleGenerator.generateForStage(stage: currentStage, level: currentLevel);
    }

    // IMPORTANT: clear foundWords/selected and cancel the old per-second
    // timer synchronously, right after swapping in the new puzzle, with no
    // `await` in between. Previously the two storage writes below ran
    // first, and if the old timer's 1s tick fired during that await gap it
    // would call notifyListeners() with the NEW puzzle but the OLD (still
    // uncleared) foundWords — since early levels all share the same word
    // count, `allFound` (a length-only comparison) spuriously matched and
    // instantly auto-completed the level the player hadn't even played yet.
    _resetPuzzleState();
    notifyListeners();

    if (!dailyMode) {
      await _advanceProgress(currentStage, currentLevel);
    }
  }

  /// Moves the saved progression frontier to (stage, level) if that is
  /// ahead of where it is now. Never moves it backwards, so replaying an
  /// older level or playing the Daily Challenge can't lose progress.
  Future<void> _advanceProgress(int stage, int level) async {
    final ahead = stage > progressStage || (stage == progressStage && level > progressLevel);
    if (!ahead) return;
    progressStage = stage;
    progressLevel = level;
    await storage.setCurrentStage(stage);
    await storage.setCurrentLevel(level);
  }

  Future<void> resetCurrentPuzzle() async {
    await loadLevel(currentStage, currentLevel, dailyMode: daily);
  }

  /// Ad-hoc puzzle generation for a specific category/difficulty, independent
  /// of stage progression (used by dev tooling and tests).
  Future<void> newPuzzle({String? cat, String? diff, bool dailyMode = false}) async {
    if (dailyMode) {
      await loadLevel(1, 1, dailyMode: true);
      return;
    }

    daily = false;
    difficulty = diff ?? difficulty;
    category = cat ?? category;
    puzzle = PuzzleGenerator.generate(category: category, difficulty: difficulty, level: 1);

    _resetPuzzleState();
    notifyListeners();
  }

  void selectCell(int idx) {
    if (selected.contains(idx)) return;
    selected.add(idx);
    sound.playNote(selected.length);
    _haptic(HapticFeedback.selectionClick);
    notifyListeners();
  }

  void updateSelection(List<int> cells) {
    if (cells.length != selected.length ||
        (cells.isNotEmpty && cells.last != (selected.isNotEmpty ? selected.last : -1))) {
      sound.playNote(cells.length);
      _haptic(HapticFeedback.selectionClick);
    }
    selected = List<int>.from(cells);
    notifyListeners();
  }

  void clearSelection() {
    selected.clear();
    notifyListeners();
  }

  /// Combo streak management
  void _startComboCountdown() {
    comboRemainingSeconds = 25;
    _runComboCountdown();
  }

  void _runComboCountdown() {
    _comboCountdownTimer?.cancel();
    _comboCountdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (comboRemainingSeconds > 0) {
        comboRemainingSeconds--;
        notifyListeners();
      } else {
        _resetCombo();
      }
    });
  }

  void _resetCombo({bool notify = true}) {
    final hadCombo = comboStreak > 0;
    comboStreak = 0;
    comboRemainingSeconds = 0;
    lastWordFoundTime = null;
    _comboCountdownTimer?.cancel();
    _comboCountdownTimer = null;
    if (hadCombo && notify) {
      notifyListeners();
    }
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

        // Combo calculation
        final now = DateTime.now();
        // The countdown is frozen while paused, so use it rather than wall time.
        if (comboStreak > 0 && comboRemainingSeconds > 0) {
          comboStreak++;
        } else {
          comboStreak = 1;
        }
        lastWordFoundTime = now;
        _startComboCountdown();

        // Pentatonic feedback scaled with combo level
        sound.playNote((comboStreak + 1).clamp(1, 8));
        _haptic(HapticFeedback.mediumImpact);
        sound.playWordFound();

        // Award base coins + combo multiplier bonus
        int earnedCoins = 5;
        if (comboStreak > 1) {
          earnedCoins += (comboStreak * 2);
        }
        coins += earnedCoins;
        storage.setCoins(coins);
        selected.clear();

        if (allFound) {
          _handleLevelVictory();
        }

        notifyListeners();
        return true;
      }
    }

    // 2. Check for Extra Words (valid dictionary words outside target list)
    final wordSpelled = _getSpelledWord();
    if (wordSpelled.length >= 3 &&
        !foundWords.contains(wordSpelled) &&
        !extraWordsFound.contains(wordSpelled)) {
      final stageWords = getWordsForStage(category);
      if (stageWords != null && stageWords.contains(wordSpelled)) {
        extraWordsFound.add(wordSpelled);
        extraWordsFoundInStage.add(wordSpelled);
        extraWordsCount++;
        storage.setExtraWordsCount(extraWordsCount);
        lastFoundExtraWord = wordSpelled;

        // Reward +25 Coins every 5 extra words
        if (extraWordsCount % 5 == 0) {
          coins += 25;
          storage.setCoins(coins);
        }

        _haptic(HapticFeedback.lightImpact);
        sound.playHint();
        selected.clear();
        notifyListeners();
        return true;
      }
    }

    // 3. Selection was invalid. Only a real swipe (2+ cells) counts as a
    // miss and breaks the combo; a stray single-cell tap doesn't.
    if (selected.length > 1) _resetCombo();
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
    _timer = null;
    _comboCountdownTimer?.cancel();

    // Snapshot the won board before any await: a fast NEXT tap can load
    // the next level while the writes below are still in flight.
    final wonDaily = daily;
    final stage = currentStage;
    final level = currentLevel;

    // Star calculation
    if (elapsedSeconds <= 45 && hintsUsedInPuzzle == 0) {
      starsEarned = 3;
    } else if (elapsedSeconds <= 90 && hintsUsedInPuzzle <= 1) {
      starsEarned = 2;
    } else {
      starsEarned = 1;
    }

    if (wonDaily) {
      if (isDailyCompletedToday) {
        // Replaying today's puzzle: no second reward or streak bump.
        levelRewardCoins = 0;
        dailyStreakBonusCoins = 0;
      } else {
        // Streak continues only if the last daily was solved yesterday.
        final last = await storage.getDailyCompletedDate();
        dailyStreak = (last == _dateStr(DateTime.now().subtract(const Duration(days: 1))))
            ? dailyStreak + 1
            : 1;
        await storage.setDailyStreak(dailyStreak);
        await storage.setDailyCompletedDate(_todayDateStr());

        dailyStreakBonusCoins = (dailyStreak >= 7 && dailyStreak % 7 == 0)
            ? 50
            : ((dailyStreak >= 3 && dailyStreak % 3 == 0) ? 20 : 0);
        levelRewardCoins = 50 + dailyStreakBonusCoins;
        isDailyCompletedToday = true;
        coins += levelRewardCoins;
        await storage.setCoins(coins);

        // Unlock Daily Scholar Stamp
        const stampId = 'daily_champion';
        final newlyUnlocked = await storage.unlockStamp(stampId);
        if (newlyUnlocked) {
          unlockedStamps.add(stampId);
          newlyUnlockedStamp = allStamps.firstWhere((s) => s.id == stampId);
        }
      }
    } else {
      final boss = isBossLevel(stage, level);
      const baseCoins = 25;
      levelRewardCoins = boss ? (baseCoins * 2.5).round() : baseCoins;
      coins += levelRewardCoins;

      // Persist progression first: it's the most important state to survive
      // the app being closed right after a win.
      if (boss) {
        if (stage < totalStages) {
          if (stage + 1 > unlockedStage) {
            unlockedStage = stage + 1;
            await storage.setMaxUnlockedStage(unlockedStage);
          }
          await _advanceProgress(stage + 1, 1);
        } else {
          // Stage 1,000's boss cleared: Endless Mode starts now, so a restart
          // (or Home → Play) resumes in Endless instead of replaying Stage 1,000.
          isEndless = true;
          await _advanceProgress(totalStages, levelsInStage(totalStages) + 1);
        }
      } else {
        await _advanceProgress(stage, level + 1);
      }

      await storage.setCoins(coins);
      await storage.setStars(stage, level, starsEarned);

      // Chapter Milestone Stamp (every 50 stages) comes with a Chapter Chest.
      if (boss && stage % stagesPerChapter == 0) {
        final stampId = 'milestone_$stage';
        final newlyUnlocked = await storage.unlockStamp(stampId);
        if (newlyUnlocked) {
          unlockedStamps.add(stampId);
          newlyUnlockedStamp = allStamps.firstWhere((s) => s.id == stampId);

          chapterChestCoins = 150;
          coins += chapterChestCoins;
          await storage.setCoins(coins);
        }
      }

      // Smart In-App Review: ask at most once after clearing a positive milestone
      if (boss && (stage == 5 || stage == 50) && !hasRequestedReview) {
        _maybeRequestInAppReview();
      }
    }

    sound.playLevelWin();
    notifyListeners();
  }

  Future<void> _maybeRequestInAppReview() async {
    if (hasRequestedReview) return;
    hasRequestedReview = true;
    await storage.setHasRequestedReview(true);
    try {
      final reviewer = InAppReview.instance;
      if (await reviewer.isAvailable()) {
        await reviewer.requestReview();
      }
    } catch (_) {
      // Ignore on unsupported platforms or test bindings.
    }
  }

  void clearNewlyUnlockedStamp() {
    newlyUnlockedStamp = null;
    notifyListeners();
  }

  /// Advances to the next level within the current stage (non-boss win), or
  /// keeps counting up indefinitely once Endless Mode has begun.
  Future<void> nextLevel() async {
    if (daily) {
      await loadLevel(1, 1, dailyMode: true);
      return;
    }
    if (isEndless && currentStage == totalStages) {
      await loadLevel(totalStages, currentLevel + 1);
      return;
    }
    if (currentLevel < levelsInStage(currentStage)) {
      await loadLevel(currentStage, currentLevel + 1);
    }
  }

  /// Advances directly to Stage+1 Level 1 after a boss-level win, or begins
  /// Endless Mode once Stage 1,000's boss level has been cleared.
  Future<void> nextStage() async {
    if (daily) {
      await loadLevel(1, 1, dailyMode: true);
      return;
    }

    if (currentStage >= totalStages) {
      isEndless = true;
      await loadLevel(totalStages, levelsInStage(totalStages) + 1);
      return;
    }

    final nextStageNum = currentStage + 1;
    if (nextStageNum > unlockedStage) {
      unlockedStage = nextStageNum;
      await storage.setMaxUnlockedStage(unlockedStage);
    }
    await loadLevel(nextStageNum, 1);
  }

  /// Activate a Hint:
  /// Uses a free hint if available (> 0), or 50 coins.
  Future<bool> hint() async {
    if (hints <= 0 && coins < hintCost) return false;
    final p = puzzle;
    if (p == null) return false;

    // Find first un-found target word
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
      coins -= hintCost;
      await storage.setCoins(coins);
    }

    hintsUsedInPuzzle++;
    highlightedHintIndex = target.indices.first;
    sound.playHint();
    _haptic(HapticFeedback.heavyImpact);

    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 5), () {
      highlightedHintIndex = null;
      notifyListeners();
    });

    notifyListeners();
    return true;
  }

  /// Grants 1 free hint from rewarded video ad and immediately activates it
  Future<void> grantFreeHintAndActivate() async {
    hints += 1;
    await storage.setHints(hints);
    await hint();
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
    _comboCountdownTimer?.cancel();
    _hintTimer?.cancel();
    super.dispose();
  }
}
