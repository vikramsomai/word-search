import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _coins = 'coins';
  static const _hints = 'hints';
  static const _completed = 'completed';
  static const _dailyDate = 'daily_date';
  static const _dailyStreak = 'daily_streak';
  static const _soundMuted = 'sound_muted';
  static const _darkTheme = 'dark_theme';
  static const _unlockedStage = 'unlocked_stage';
  static const _extraWords = 'extra_words_count';
  static const _unlockedStamps = 'unlocked_stamps';
  static const _riddleMode = 'riddle_mode';
  static const _currentStage = 'current_stage';
  static const _currentLevel = 'current_level';
  static const _highestUnlockedLevelInMaxStage = 'highest_unlocked_level_in_max_stage';
  static const _hapticsEnabled = 'haptics_enabled';
  static const _schemaV2Migrated = 'schema_v2_migrated';
  static const _unlockedBoardPalettes = 'unlocked_board_palettes';
  static const _selectedBoardPalette = 'selected_board_palette';
  static const _unlockedSwipeTrails = 'unlocked_swipe_trails';
  static const _selectedSwipeTrail = 'selected_swipe_trail';
  static const _hasRequestedReview = 'has_requested_in_app_review';

  Future<int> getCoins() async =>
      (await SharedPreferences.getInstance()).getInt(_coins) ?? 100;
  Future<void> setCoins(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_coins, v);

  Future<int> getHints() async =>
      (await SharedPreferences.getInstance()).getInt(_hints) ?? 3;
  Future<void> setHints(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_hints, v);

  Future<int> getMaxUnlockedStage() async =>
      (await SharedPreferences.getInstance()).getInt(_unlockedStage) ?? 1;
  Future<void> setMaxUnlockedStage(int stage) async {
    final p = await SharedPreferences.getInstance();
    final cur = p.getInt(_unlockedStage) ?? 1;
    if (stage > cur) {
      await p.setInt(_unlockedStage, stage);
    }
  }

  Future<int> getExtraWordsCount() async =>
      (await SharedPreferences.getInstance()).getInt(_extraWords) ?? 0;
  Future<void> setExtraWordsCount(int count) async =>
      (await SharedPreferences.getInstance()).setInt(_extraWords, count);

  Future<Set<String>> getCompleted() async =>
      ((await SharedPreferences.getInstance()).getStringList(_completed) ?? [])
          .toSet();

  Future<void> addCompleted(String k) async {
    final p = await SharedPreferences.getInstance();
    final l = p.getStringList(_completed) ?? [];
    if (!l.contains(k)) {
      l.add(k);
      await p.setStringList(_completed, l);
    }
  }

  Future<int> getCategoryLevel(String category) async =>
      (await SharedPreferences.getInstance()).getInt('${category}_level') ?? 1;

  Future<void> setCategoryLevel(String category, int level) async =>
      (await SharedPreferences.getInstance()).setInt('${category}_level', level);

  Future<String?> getDailyCompletedDate() async =>
      (await SharedPreferences.getInstance()).getString(_dailyDate);

  Future<void> setDailyCompletedDate(String dateStr) async =>
      (await SharedPreferences.getInstance()).setString(_dailyDate, dateStr);

  Future<int> getDailyStreak() async =>
      (await SharedPreferences.getInstance()).getInt(_dailyStreak) ?? 0;

  Future<void> setDailyStreak(int streak) async =>
      (await SharedPreferences.getInstance()).setInt(_dailyStreak, streak);

  Future<bool> getSoundMuted() async =>
      (await SharedPreferences.getInstance()).getBool(_soundMuted) ?? false;

  Future<void> setSoundMuted(bool muted) async =>
      (await SharedPreferences.getInstance()).setBool(_soundMuted, muted);

  Future<bool> getMusicEnabled() async =>
      (await SharedPreferences.getInstance()).getBool('music_enabled') ?? true;

  Future<void> setMusicEnabled(bool enabled) async =>
      (await SharedPreferences.getInstance()).setBool('music_enabled', enabled);

  Future<bool> getDarkTheme() async =>
      (await SharedPreferences.getInstance()).getBool(_darkTheme) ?? true;

  Future<void> setDarkTheme(bool isDark) async =>
      (await SharedPreferences.getInstance()).setBool(_darkTheme, isDark);

  /// Stars are keyed by (stage, level), not category/theme name: themes
  /// cycle and repeat every 100 stages, but stage numbers never do.
  Future<int> getStars(int stage, int level) async =>
      (await SharedPreferences.getInstance()).getInt('stars_${stage}_$level') ?? 0;

  Future<void> setStars(int stage, int level, int stars) async {
    final p = await SharedPreferences.getInstance();
    final cur = p.getInt('stars_${stage}_$level') ?? 0;
    if (stars > cur) {
      await p.setInt('stars_${stage}_$level', stars);
    }
  }

  /// Stamps Collection Persistence
  Future<Set<String>> getUnlockedStamps() async =>
      ((await SharedPreferences.getInstance()).getStringList(_unlockedStamps) ?? [])
          .toSet();

  Future<bool> unlockStamp(String stampId) async {
    final p = await SharedPreferences.getInstance();
    final l = p.getStringList(_unlockedStamps) ?? [];
    if (!l.contains(stampId)) {
      l.add(stampId);
      await p.setStringList(_unlockedStamps, l);
      return true;
    }
    return false;
  }

  /// Clue / Riddle Mode Persistence
  Future<bool> getRiddleMode() async =>
      (await SharedPreferences.getInstance()).getBool(_riddleMode) ?? false;

  Future<void> setRiddleMode(bool enabled) async =>
      (await SharedPreferences.getInstance()).setBool(_riddleMode, enabled);

  /// Current position within the 1,000-stage structure.
  Future<int> getCurrentStage() async =>
      (await SharedPreferences.getInstance()).getInt(_currentStage) ?? 1;

  Future<void> setCurrentStage(int stage) async =>
      (await SharedPreferences.getInstance()).setInt(_currentStage, stage);

  Future<int> getCurrentLevel() async =>
      (await SharedPreferences.getInstance()).getInt(_currentLevel) ?? 1;

  Future<void> setCurrentLevel(int level) async =>
      (await SharedPreferences.getInstance()).setInt(_currentLevel, level);

  Future<int> getHighestUnlockedLevelInMaxStage() async =>
      (await SharedPreferences.getInstance()).getInt(_highestUnlockedLevelInMaxStage) ?? 1;

  Future<void> setHighestUnlockedLevelInMaxStage(int level) async {
    final p = await SharedPreferences.getInstance();
    final cur = p.getInt(_highestUnlockedLevelInMaxStage) ?? 1;
    if (level > cur) {
      await p.setInt(_highestUnlockedLevelInMaxStage, level);
    }
  }

  Future<bool> getHapticsEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_hapticsEnabled) ?? true;

  Future<void> setHapticsEnabled(bool enabled) async =>
      (await SharedPreferences.getInstance()).setBool(_hapticsEnabled, enabled);

  /// Board Palette & Swipe Trail Customization Persistence
  Future<Set<String>> getUnlockedBoardPalettes() async {
    final list = (await SharedPreferences.getInstance())
            .getStringList(_unlockedBoardPalettes) ??
        const ['classic'];
    return {'classic', ...list};
  }

  Future<void> unlockBoardPalette(String id) async {
    final p = await SharedPreferences.getInstance();
    final set = <String>{'classic', ...(p.getStringList(_unlockedBoardPalettes) ?? const <String>[])};
    if (set.add(id)) {
      await p.setStringList(_unlockedBoardPalettes, set.toList());
    }
  }

  Future<String> getSelectedBoardPalette() async =>
      (await SharedPreferences.getInstance()).getString(_selectedBoardPalette) ?? 'classic';

  Future<void> setSelectedBoardPalette(String id) async =>
      (await SharedPreferences.getInstance()).setString(_selectedBoardPalette, id);

  Future<Set<String>> getUnlockedSwipeTrails() async {
    final list = (await SharedPreferences.getInstance())
            .getStringList(_unlockedSwipeTrails) ??
        const ['capsule'];
    return {'capsule', ...list};
  }

  Future<void> unlockSwipeTrail(String id) async {
    final p = await SharedPreferences.getInstance();
    final set = <String>{'capsule', ...(p.getStringList(_unlockedSwipeTrails) ?? const <String>[])};
    if (set.add(id)) {
      await p.setStringList(_unlockedSwipeTrails, set.toList());
    }
  }

  Future<String> getSelectedSwipeTrail() async =>
      (await SharedPreferences.getInstance()).getString(_selectedSwipeTrail) ?? 'capsule';

  Future<void> setSelectedSwipeTrail(String id) async =>
      (await SharedPreferences.getInstance()).setString(_selectedSwipeTrail, id);

  Future<bool> getHasRequestedReview() async =>
      (await SharedPreferences.getInstance()).getBool(_hasRequestedReview) ?? false;

  Future<void> setHasRequestedReview(bool requested) async =>
      (await SharedPreferences.getInstance()).setBool(_hasRequestedReview, requested);

  /// One-shot migration from the old 100-stage/1-level-per-stage model to
  /// the 1,000-stage/20-30-level-per-stage model. Coins, hints, stamps,
  /// theme, and sound settings are preserved; stage/level position resets
  /// since the old stage numbers don't map to anything meaningful here.
  /// Safe to call on every app start — only runs its body once.
  Future<void> migrateToStageV2() async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool(_schemaV2Migrated) ?? false) return;
    await p.setInt(_currentStage, 1);
    await p.setInt(_currentLevel, 1);
    await p.setInt(_unlockedStage, 1);
    await p.setInt(_highestUnlockedLevelInMaxStage, 1);
    await p.setBool(_schemaV2Migrated, true);
  }
}
