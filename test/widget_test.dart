import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_search_game/providers/game_provider.dart';
import 'package:word_search_game/screens/home_screen.dart';
import 'package:word_search_game/services/sound_service.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'sound_muted': true});
    SoundService().isMuted = true;
  });

  testWidgets('HomeScreen renders WORD SEARCH title', (WidgetTester tester) async {
    final game = GameProvider();
    await game.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: game,
        child: MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            textTheme: GoogleFonts.nunitoTextTheme(),
          ),
          home: const HomeScreen(),
        ),
      ),
    );

    // Pump once to let the first frame build
    await tester.pump();

    expect(find.text('WORD SEARCH'), findsOneWidget);
    expect(find.text('Daily Challenge'), findsOneWidget);

    game.dispose();
  });
}
