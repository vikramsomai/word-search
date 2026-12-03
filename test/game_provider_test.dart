import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_search_game/data/word_clues.dart';
import 'package:word_search_game/models/stamp_item.dart';
import 'package:word_search_game/providers/game_provider.dart';
import 'package:word_search_game/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'sound_muted': true});
    SoundService().isMuted = true;
  });

  test('GameProvider initializes and generates puzzle correctly', () async {
    final game = GameProvider();
    await game.load();

    expect(game.coins, 100);
    expect(game.hints, 3);
    expect(game.foundWords.isEmpty, true);

    await game.newPuzzle(cat: 'Animals', diff: 'Easy');
    expect(game.puzzle, isNotNull);
    expect(game.puzzle!.words.isNotEmpty, true);
    expect(game.allFound, false);

    game.dispose();
  });

  test('GameProvider correctly validates word selection and completes level', () async {
    final game = GameProvider();
    await game.load();
    await game.newPuzzle(cat: 'Animals', diff: 'Easy');

    final firstWord = game.puzzle!.words.first;
    game.updateSelection(firstWord.indices);

    final success = game.checkSelection();
    expect(success, true);
    expect(game.foundWords.contains(firstWord.word), true);

    // Find all remaining words
    for (final w in game.puzzle!.words) {
      if (!game.foundWords.contains(w.word)) {
        game.updateSelection(w.indices);
        game.checkSelection();
      }
    }

    expect(game.allFound, true);
    expect(game.starsEarned > 0, true);

    await Future.delayed(const Duration(milliseconds: 50));
    game.dispose();
  });

  test('Combo Streak increments on quick successive words and resets on invalid drag', () async {
    final game = GameProvider();
    await game.load();
    await game.newPuzzle(cat: 'Animals', diff: 'Easy');

    expect(game.comboStreak, 0);

    // Solve first word -> combo = 1
    final w1 = game.puzzle!.words[0];
    game.updateSelection(w1.indices);
    game.checkSelection();
    expect(game.comboStreak, 1);
    expect(game.comboRemainingSeconds, 25);

    // Solve second word -> combo = 2
    if (game.puzzle!.words.length > 1) {
      final w2 = game.puzzle!.words[1];
      game.updateSelection(w2.indices);
      game.checkSelection();
      expect(game.comboStreak, 2);
    }

    // Invalid drag resets combo streak
    game.updateSelection([9999, 9998]);
    final failed = game.checkSelection();
    expect(failed, false);
    expect(game.comboStreak, 0);

    game.dispose();
  });

  test('WordClueService provides 1-line clues and masked spelling in riddle mode', () {
    final clue = WordClueService.getClue('MUFFIN');
    expect(clue.contains('baked treat'), true);

    final fallbackClue = WordClueService.getClue('XYZ123', category: 'Testing');
    expect(fallbackClue.contains('Testing'), true);

    final masked = WordClueService.getMaskedSpelling('STAR');
    expect(masked, '● ● ● ● (4)');
  });

  test('Stamps catalog contains 21 entries (20 chapter milestones + daily) and can unlock in storage', () async {
    expect(allStamps.length, 21);
    final milestone50 = allStamps.firstWhere((s) => s.id == 'milestone_50');
    expect(milestone50.stageMilestone, 50);

    final game = GameProvider();
    await game.load();

    final newlyUnlocked = await game.storage.unlockStamp('milestone_50');
    expect(newlyUnlocked, true);

    final stamps = await game.storage.getUnlockedStamps();
    expect(stamps.contains('milestone_50'), true);

    // Subsequent unlock returns false (already unlocked)
    final duplicate = await game.storage.unlockStamp('milestone_50');
    expect(duplicate, false);

    game.dispose();
  });

  test('Board palettes and swipe trails can be purchased, equipped, and persisted', () async {
    final game = GameProvider();
    await game.load();
    game.coins = 300;

    expect(game.activeBoardPalette.id, 'classic');
    expect(game.activeSwipeTrail.id, 'capsule');

    // Purchase Forest Sage palette (150 coins)
    final boughtPalette = await game.selectOrBuyBoardPalette('forest_sage');
    expect(boughtPalette, true);
    expect(game.coins, 150);
    expect(game.selectedBoardPaletteId, 'forest_sage');
    expect(await game.storage.getSelectedBoardPalette(), 'forest_sage');

    // Purchase Gradient Ribbon swipe trail (100 coins)
    final boughtTrail = await game.selectOrBuySwipeTrail('gradient_ribbon');
    expect(boughtTrail, true);
    expect(game.coins, 50);
    expect(game.selectedSwipeTrailId, 'gradient_ribbon');
    expect(await game.storage.getSelectedSwipeTrail(), 'gradient_ribbon');

    // Insufficient coins prevents purchase
    final failedPalette = await game.selectOrBuyBoardPalette('deep_ocean');
    expect(failedPalette, false);
    expect(game.selectedBoardPaletteId, 'forest_sage');

    game.dispose();
  });

  test('Daily Challenge awards streak milestone bonus on 3-day streak', () async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yStr =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'sound_muted': true,
      'daily_date': yStr,
      'daily_streak': 2,
    });

    final game = GameProvider();
    await game.load();
    await game.loadLevel(1, 1, dailyMode: true);

    for (final w in game.puzzle!.words) {
      game.updateSelection(w.indices);
      game.checkSelection();
    }

    await Future.delayed(const Duration(milliseconds: 50));
    expect(game.dailyStreak, 3);
    expect(game.dailyStreakBonusCoins, 20);
    expect(game.levelRewardCoins, 70);
    expect(game.dailyStreakMilestoneLabel, '3-Day Streak Milestone');

    game.dispose();
  });
}
