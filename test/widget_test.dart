import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_search_game/main.dart';
import 'package:word_search_game/providers/game_provider.dart';
import 'package:word_search_game/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'sound_muted': true});
    SoundService().isMuted = true;
  });

  testWidgets('App renders Home Screen title smoke test', (WidgetTester tester) async {
    final game = GameProvider();
    await game.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: game,
        child: const MyApp(),
      ),
    );

    expect(find.text('WORD SEARCH'), findsOneWidget);
    game.dispose();
  });
}
