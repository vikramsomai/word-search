import 'package:flutter/widgets.dart';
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

  test('SoundService BGM enabled and music mute toggle', () {
    final sound = SoundService();
    expect(sound.isBgmEnabled, true);
    expect(sound.isMusicMuted, false);

    sound.toggleMusic();
    expect(sound.isBgmEnabled, false);
    expect(sound.isMusicMuted, true);

    sound.isBgmEnabled = true;
    expect(sound.isBgmEnabled, true);
    expect(sound.isMusicMuted, false);
  });

  test('SoundService lifecycle observer handles background and foreground states', () {
    final sound = SoundService();
    sound.initLifecycleObserver();

    // App moves to background
    sound.didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(sound.isBgmPlaying, false);

    // App returns to foreground with BGM enabled
    sound.isBgmEnabled = true;
    sound.didChangeAppLifecycleState(AppLifecycleState.resumed);

    // App moves to hidden and detached
    sound.didChangeAppLifecycleState(AppLifecycleState.hidden);
    sound.didChangeAppLifecycleState(AppLifecycleState.detached);
    expect(sound.isBgmPlaying, false);

    sound.dispose();
  });
}
