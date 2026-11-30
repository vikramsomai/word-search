import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
}
