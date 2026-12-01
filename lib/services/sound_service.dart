import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

/// Production-ready sound manager handling SFX, pooled notes, and background music (BGM).
/// Observes AppLifecycleState to cleanly pause/resume audio and configures audio focus
/// to avoid conflicts with other media apps.
class SoundService with WidgetsBindingObserver {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;

  SoundService._internal();

  bool isMuted = false;
  bool isBgmEnabled = true;

  bool get isMusicMuted => !isBgmEnabled;
  set isMusicMuted(bool val) {
    isBgmEnabled = !val;
    if (isBgmEnabled) {
      startBgm();
    } else {
      pauseBgm();
    }
  }

  bool _initialized = false;
  bool _lifecycleObserverAttached = false;
  bool _isBgmPlaying = false;
  bool _wasBgmPlayingBeforePause = false;

  // Monotonically increasing token identifying the most recent BGM
  // start/pause/resume/stop request. Each operation checks this after every
  // await to bail out cleanly if a newer operation has since superseded it,
  // instead of using a boolean "is busy" guard that can get permanently
  // stuck true if a call is abandoned mid-flight (e.g. a screen disposing
  // and firing stopBgm() right as the next screen's initState fires
  // startBgm()).
  int _bgmOpId = 0;

  final List<AudioPlayer> _notePlayers = [];
  int _currentNotePlayer = 0;
  static const int _poolSize = 5;

  AudioPlayer? _sfxPlayer;
  AudioPlayer? _bgmPlayer;
  StreamSubscription<PlayerState>? _bgmStateSubscription;

  /// Public getter to check whether BGM is currently actively playing
  bool get isBgmPlaying => _isBgmPlaying;

  /// Initializes lifecycle observation and audio focus configuration.
  void initLifecycleObserver() {
    if (!_lifecycleObserverAttached) {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleObserverAttached = true;
    }
  }

  Future<void>? _initFuture;

  /// Concurrent callers (e.g. a button tap sound and startBgm on the same
  /// frame) share one initialization instead of each creating players.
  Future<void> _ensureInitialized() {
    initLifecycleObserver();
    if (_initialized) return Future.value();
    return _initFuture ??= _initPlayers().whenComplete(() => _initFuture = null);
  }

  Future<void> _initPlayers() async {
    if (_initialized) return;

    // Audio focus/context configuration is best-effort: some OEM Android
    // builds reject certain context combinations. A failure here must never
    // block creating the actual players below, or audio stays silent for
    // the whole session.
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            // Both `mixWithOthers` and `duckOthers` are only valid with the
            // playback/playAndRecord/multiRoute categories in the installed
            // audioplayers version; combining either with `ambient` throws
            // an assertion on every single call. `ambient` already mixes
            // with other apps' audio by default without ducking it, which
            // is an acceptable trade-off here.
            options: const {},
          ),
        ),
      );
    } catch (e) {
      debugPrint('SoundService: audio context configuration failed (continuing anyway): $e');
    }

    try {
      // Low latency note players pool
      for (int i = 0; i < _poolSize; i++) {
        final p = AudioPlayer();
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setReleaseMode(ReleaseMode.stop);
        _notePlayers.add(p);
      }

      // SFX player
      final sfx = AudioPlayer();
      await sfx.setPlayerMode(PlayerMode.lowLatency);
      await sfx.setReleaseMode(ReleaseMode.stop);
      _sfxPlayer = sfx;

      // Looping BGM player
      final bgm = AudioPlayer();
      await bgm.setPlayerMode(PlayerMode.mediaPlayer);
      await bgm.setReleaseMode(ReleaseMode.loop);
      _bgmPlayer = bgm;

      // Listen to player state changes to keep track of external audio interruptions
      _bgmStateSubscription?.cancel();
      _bgmStateSubscription = _bgmPlayer?.onPlayerStateChanged.listen((state) {
        _isBgmPlaying = (state == PlayerState.playing);
      });

      // Only mark initialization complete once the players actually exist,
      // so a failure here lets the next call retry from scratch instead of
      // leaving audio permanently disabled for the session.
      _initialized = true;
    } catch (e) {
      debugPrint('SoundService: player initialization failed: $e');
    }
  }

  // ── App Lifecycle Handling ──

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        // App moving to background: pause music if playing
        if (_isBgmPlaying) {
          _wasBgmPlayingBeforePause = true;
          pauseBgm();
        }
        break;

      case AppLifecycleState.resumed:
        // App returning to foreground: resume only if enabled and was playing before
        if (_wasBgmPlayingBeforePause && isBgmEnabled) {
          _wasBgmPlayingBeforePause = false;
          resumeBgm();
        }
        break;

      case AppLifecycleState.detached:
        stopBgm();
        break;
    }
  }

  // ── Sound & Music Toggles ──

  void toggleMute() {
    isMuted = !isMuted;
  }

  void toggleMusic() {
    isBgmEnabled = !isBgmEnabled;
    if (isBgmEnabled) {
      startBgm();
    } else {
      pauseBgm();
    }
  }

  // ── Background Music Controls (race-safe via generation token) ──

  Future<void> startBgm() async {
    if (!isBgmEnabled) return;
    final opId = ++_bgmOpId;

    try {
      await _ensureInitialized();
      if (opId != _bgmOpId) return; // superseded while initializing
      final player = _bgmPlayer;
      if (player == null) return;

      await player.stop();
      if (opId != _bgmOpId) return;
      await player.setVolume(0.35);
      if (opId != _bgmOpId) return;
      await player.play(AssetSource('audio/game_bgm.wav'));
      if (opId != _bgmOpId) {
        // A newer request superseded this one while we were starting
        // playback; leave the newer request in control.
        return;
      }
      _isBgmPlaying = true;
      _wasBgmPlayingBeforePause = false;
    } catch (e) {
      debugPrint('SoundService startBgm error: $e');
    }
  }

  Future<void> pauseBgm() async {
    final opId = ++_bgmOpId;
    try {
      final player = _bgmPlayer;
      if (player == null) return;
      await player.pause();
      if (opId != _bgmOpId) return;
      _isBgmPlaying = false;
    } catch (e) {
      debugPrint('SoundService pauseBgm error: $e');
    }
  }

  Future<void> resumeBgm() async {
    if (!isBgmEnabled) return;
    final opId = ++_bgmOpId;

    try {
      await _ensureInitialized();
      if (opId != _bgmOpId) return;
      final player = _bgmPlayer;
      if (player == null) return;

      if (player.state == PlayerState.paused) {
        await player.resume();
      } else {
        await player.setVolume(0.35);
        await player.play(AssetSource('audio/game_bgm.wav'));
      }
      if (opId != _bgmOpId) return;
      _isBgmPlaying = true;
    } catch (e) {
      debugPrint('SoundService resumeBgm error: $e');
    }
  }

  Future<void> stopBgm() async {
    _wasBgmPlayingBeforePause = false;
    final opId = ++_bgmOpId;
    try {
      final player = _bgmPlayer;
      if (player == null) return;
      await player.stop();
      if (opId != _bgmOpId) return;
      _isBgmPlaying = false;
    } catch (e) {
      debugPrint('SoundService stopBgm error: $e');
    }
  }

  // ── SFX & Audio Feedback ──

  Future<void> playNote(int index) async {
    if (isMuted) return;
    try {
      await _ensureInitialized();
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
      debugPrint('SoundService playNote error: $e');
    }
  }

  Future<void> playWordFound() async {
    if (isMuted) return;
    try {
      await _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(1.0);
      await _sfxPlayer?.play(AssetSource('audio/word_found.ogg'));
    } catch (e) {
      debugPrint('SoundService playWordFound error: $e');
    }
  }

  Future<void> playLevelWin() async {
    if (isMuted) return;
    try {
      await _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(1.0);
      await _sfxPlayer?.play(AssetSource('audio/level_win.ogg'));
    } catch (e) {
      debugPrint('SoundService playLevelWin error: $e');
    }
  }

  Future<void> playHint() async {
    if (isMuted) return;
    try {
      await _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(1.0);
      await _sfxPlayer?.play(AssetSource('audio/hint.ogg'));
    } catch (e) {
      debugPrint('SoundService playHint error: $e');
    }
  }

  Future<void> playButtonTap() async {
    if (isMuted) return;
    try {
      await _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(0.7);
      await _sfxPlayer?.play(AssetSource('audio/button_tap.ogg'));
    } catch (e) {
      debugPrint('SoundService playButtonTap error: $e');
    }
  }

  Future<void> playCoin() async {
    if (isMuted) return;
    try {
      await _ensureInitialized();
      await _sfxPlayer?.stop();
      await _sfxPlayer?.setVolume(0.85);
      await _sfxPlayer?.play(AssetSource('audio/coin.ogg'));
    } catch (e) {
      debugPrint('SoundService playCoin error: $e');
    }
  }

  // ── Resource Cleanup ──

  void dispose() {
    if (_lifecycleObserverAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _lifecycleObserverAttached = false;
    }
    _bgmStateSubscription?.cancel();
    _bgmStateSubscription = null;

    for (final p in _notePlayers) {
      p.dispose();
    }
    _notePlayers.clear();

    _sfxPlayer?.dispose();
    _sfxPlayer = null;

    _bgmPlayer?.dispose();
    _bgmPlayer = null;

    _isBgmPlaying = false;
    _wasBgmPlayingBeforePause = false;
    _initialized = false;
  }
}
