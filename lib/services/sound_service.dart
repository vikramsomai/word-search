import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;

  SoundService._internal();

  bool _isMuted = false;
  bool get isMuted => _isMuted;
  set isMuted(bool value) {
    _isMuted = value;
  }

  bool _initialized = false;
  final List<AudioPlayer> _notePlayers = [];
  int _currentNotePlayer = 0;
  static const int _poolSize = 5;

  AudioPlayer? _sfxPlayer;

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    try {
      for (int i = 0; i < _poolSize; i++) {
        final p = AudioPlayer();
        p.setReleaseMode(ReleaseMode.stop);
        _notePlayers.add(p);
      }
      _sfxPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      debugPrint('SoundService init error: $e');
    }
  }

  void toggleMute() {
    _isMuted = !_isMuted;
  }

  Future<void> playNote(int index) async {
    if (_isMuted) return;
    try {
      _ensureInitialized();
      final clamped = index.clamp(1, 8);
      final assetPath = 'audio/note_$clamped.ogg';
      if (_notePlayers.isNotEmpty) {
        final player = _notePlayers[_currentNotePlayer];
        _currentNotePlayer = (_currentNotePlayer + 1) % _poolSize;
        await player.stop();
        await player.play(AssetSource(assetPath), volume: 0.85);
      }
    } catch (e) {
      debugPrint('Error playing note: $e');
    }
  }

  Future<void> playWordFound() async {
    if (_isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.play(AssetSource('audio/word_found.ogg'), volume: 1.0);
    } catch (e) {
      debugPrint('Error playing word found SFX: $e');
    }
  }

  Future<void> playLevelWin() async {
    if (_isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.play(AssetSource('audio/level_win.ogg'), volume: 1.0);
    } catch (e) {
      debugPrint('Error playing win SFX: $e');
    }
  }

  Future<void> playHint() async {
    if (_isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.play(AssetSource('audio/hint.ogg'), volume: 1.0);
    } catch (e) {
      debugPrint('Error playing hint SFX: $e');
    }
  }

  Future<void> playButtonTap() async {
    if (_isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.play(AssetSource('audio/button_tap.ogg'), volume: 0.6);
    } catch (e) {
      debugPrint('Error playing button tap SFX: $e');
    }
  }

  Future<void> playCoin() async {
    if (_isMuted) return;
    try {
      _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.play(AssetSource('audio/coin.ogg'), volume: 0.8);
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
    _initialized = false;
  }
}
