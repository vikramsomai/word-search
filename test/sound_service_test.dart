import 'package:flutter_test/flutter_test.dart';
import 'package:word_search_game/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SoundService initial state and mute toggle', () {
    final sound = SoundService();
    expect(sound.isMuted, false);

    sound.toggleMute();
    expect(sound.isMuted, true);

    sound.toggleMute();
    expect(sound.isMuted, false);

    sound.isMuted = true;
    expect(sound.isMuted, true);
  });
}
