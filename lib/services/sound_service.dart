import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;

  SoundService._internal();

  bool isMuted = false;
  bool isMusicMuted = false;

  bool _initialized = false;
  final List<AudioPlayer> _notePlayers = [];
  int _currentNotePlayer = 0;
  static const int _poolSize = 5;

  AudioPlayer? _sfxPlayer;
  AudioPlayer? _bgmPlayer;

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    try {
      AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
        ),
      );

      for (int i = 0; i < _poolSize; i++) {
        final p = AudioPlayer();
        p.setPlayerMode(PlayerMode.lowLatency);
        p.setReleaseMode(ReleaseMode.stop);
        _notePlayers.add(p);
      }
      _sfxPlayer = AudioPlayer()
        ..setPlayerMode(PlayerMode.lowLatency)
        ..setReleaseMode(ReleaseMode.stop);

      _bgmPlayer = AudioPlayer()
        ..setPlayerMode(PlayerMode.mediaPlayer)
        ..setReleaseMode(ReleaseMode.loop);
    } catch (e) {
      debugPrint('SoundService init error: $e');
    }
  }

  void toggleMute() {
    isMuted = !isMuted;
  }

  void toggleMusic() {
    isMusicMuted = !isMusicMuted;
    if (isMusicMuted) {
      stopBgm();
    } else {
      startBgm();
    }
  }

  Future<void> startBgm() async {
    if (isMusicMuted) return;
    try {
      _ensureInitialized();
      if (_bgmPlayer != null) {
        await _bgmPlayer!.stop();
        await _bgmPlayer!.setVolume(0.35);
        await _bgmPlayer!.play(AssetSource('audio/game_bgm.wav'));
      }
    } catch (e) {
      debugPrint('Error starting BGM: $e');
    }
  }

  Future<void> stopBgm() async {
    try {
      await _bgmPlayer?.stop();
    } catch (e) {
      debugPrint('Error stopping BGM: $e');
    }
  }

  Future<void> playNote(int index) async {
    if (isMuted) return;
    try {
      _ensureInitialized();
      final clamped = index.clamp(1, 8);
      final assetPath = 'audio/note_$clamped.ogg';
      if (_notePlayers.isNotEmpty) {
        final player = _notePlayers[_currentNotePlayer];
        _currentNotePlayer = (_currentNotePlayer + 1) % _poolSize;
        await player.stop();
        await player.setVolume(0.9);
        await player.play(AssetSource(assetPath));
      }
    } catch (e) {
      debugPrint('Error playing note: $e');
    }
  }

  Future<void> playWordFound() async {
    if (isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(1.0);
      await _sfxPlayer?.play(AssetSource('audio/word_found.ogg'));
    } catch (e) {
      debugPrint('Error playing word found SFX: $e');
    }
  }

  Future<void> playLevelWin() async {
    if (isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(1.0);
      await _sfxPlayer?.play(AssetSource('audio/level_win.ogg'));
    } catch (e) {
      debugPrint('Error playing win SFX: $e');
    }
  }

  Future<void> playHint() async {
    if (isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(1.0);
      await _sfxPlayer?.play(AssetSource('audio/hint.ogg'));
    } catch (e) {
      debugPrint('Error playing hint SFX: $e');
    }
  }

  Future<void> playButtonTap() async {
    if (isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(0.7);
      await _sfxPlayer?.play(AssetSource('audio/button_tap.ogg'));
    } catch (e) {
      debugPrint('Error playing button tap SFX: $e');
    }
  }

  Future<void> playCoin() async {
    if (isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(0.85);
      await _sfxPlayer?.play(AssetSource('audio/coin.ogg'));
    } catch (e) {
      debugPrint('Error playing coin SFX: $e');
    }
  }

  void dispose() {
    for (final p in _notePlayers) {
      p.dispose();
    }
    _notePlayers.clear();
    _sfxPlayer?.dispose();
    _sfxPlayer = null;
    _bgmPlayer?.dispose();
    _bgmPlayer = null;
    _initialized = false;
  }
}
