import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_search_game/providers/game_provider.dart';
import 'package:word_search_game/services/sound_service.dart';
import 'package:word_search_game/widgets/word_grid.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'sound_muted': true});
    SoundService().isMuted = true;
  });

  testWidgets('WordGrid renders letters and responds to drag gesture', (tester) async {
    final game = GameProvider();
    await game.load();
    await game.newPuzzle(cat: 'Animals', diff: 'Easy');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 320,
              child: WordGrid(game: game),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(WordGrid), findsOneWidget);

    // Simulate drag gesture across the first row of WordGrid
    final grid = find.byType(WordGrid);
    final gesture = await tester.startGesture(tester.getTopLeft(grid) + const Offset(20, 20));
    await tester.pump();
    expect(game.selected.isNotEmpty, true);

    await gesture.moveBy(const Offset(80, 0));
    await tester.pump();

    expect(game.selected.length >= 2, true);

    await gesture.up();
    await tester.pump();

    game.dispose();
  });
}
