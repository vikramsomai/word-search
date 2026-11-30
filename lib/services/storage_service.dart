import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _coins = 'coins';
  static const _hints = 'hints';
  static const _completed = 'completed';
  static const _dailyDate = 'daily_date';
  static const _dailyStreak = 'daily_streak';
  static const _soundMuted = 'sound_muted';
  static const _darkTheme = 'dark_theme';

  Future<int> getCoins() async =>
      (await SharedPreferences.getInstance()).getInt(_coins) ?? 100;
  Future<void> setCoins(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_coins, v);

  Future<int> getHints() async =>
      (await SharedPreferences.getInstance()).getInt(_hints) ?? 3;
  Future<void> setHints(int v) async =>
      (await SharedPreferences.getInstance()).setInt(_hints, v);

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

  Future<bool> getDarkTheme() async =>
      (await SharedPreferences.getInstance()).getBool(_darkTheme) ?? true;

  Future<void> setDarkTheme(bool isDark) async =>
      (await SharedPreferences.getInstance()).setBool(_darkTheme, isDark);

  Future<int> getStars(String category, int level) async =>
      (await SharedPreferences.getInstance()).getInt('${category}_${level}_stars') ?? 0;

  Future<void> setStars(String category, int level, int stars) async {
    final p = await SharedPreferences.getInstance();
    final cur = p.getInt('${category}_${level}_stars') ?? 0;
    if (stars > cur) {
      await p.setInt('${category}_${level}_stars', stars);
    }
  }
}
