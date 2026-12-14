import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pipe_bloom/core/audio/audio_backend.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:provider/provider.dart';

/// Short sound effects played during Pipe Bloom gameplay and UI interactions.
///
/// All tonal SFX are harmonically tuned to F Major to blend naturally with
/// Pipe Bloom's cozy garden background track. Each entry defines its own
/// dedicated preloaded voice count, subtle organic pitch spread, and optional
/// anti-mud minimum interval (`0` = never throttled, every spam tap plays).
enum SoundEffect {
  /// Crisp ceramic-and-brass click when rotating a pipe tile.
  rotate(
    'audio/sfx_rotate.wav',
    volume: 0.86,
    voices: 6,
    pitchJitter: 0.032,
  ),

  /// Bubbling aqua water rush when new pipes connect to flowing water.
  waterConnect(
    'audio/sfx_water_connect.wav',
    volume: 0.82,
    voices: 3,
    pitchJitter: 0.025,
    minIntervalMs: 90,
  ),

  /// Sparkling floral harp chord when a flower bud blooms.
  bloom(
    'audio/sfx_bloom.wav',
    volume: 0.90,
    voices: 3,
    pitchJitter: 0.015,
    minIntervalMs: 65,
  ),

  /// Celebratory ascending garden arpeggio when all flowers bloom.
  win(
    'audio/sfx_win.wav',
    volume: 0.96,
    voices: 2,
    minIntervalMs: 300,
  ),

  /// Delicate frosted-glass click for menu, dock, settings, and dialog buttons.
  buttonTap(
    'audio/sfx_button_tap.wav',
    volume: 0.68,
    voices: 3,
    pitchJitter: 0.020,
  ),

  /// Muted brass double-knock when tapping a locked pipe tile.
  locked(
    'audio/sfx_locked.wav',
    volume: 0.78,
    voices: 2,
    pitchJitter: 0.020,
    minIntervalMs: 80,
  ),

  /// Soft downward reverse-chime when undoing a move.
  undo(
    'audio/sfx_undo.wav',
    volume: 0.75,
    voices: 3,
    pitchJitter: 0.020,
  ),

  /// Gentle crystal shimmer when activating a puzzle hint.
  hint(
    'audio/sfx_hint.wav',
    volume: 0.84,
    voices: 2,
    minIntervalMs: 120,
  );

  /// Creates a [SoundEffect] pointing to an asset under `assets/`.
  const SoundEffect(
    this.assetPath, {
    required this.volume,
    required this.voices,
    this.pitchJitter = 0,
    this.minIntervalMs = 0,
  });

  /// Path relative to `assets/` for `audioplayers`'s `AssetSource`.
  final String assetPath;

  /// Relative playback volume (`0.0..1.0`).
  final double volume;

  /// Number of preloaded dedicated voice slots allocated to this sound.
  final int voices;

  /// Subtle per-voice playback-rate spread for organic rapid repeats.
  final double pitchJitter;

  /// Minimum interval between triggers in milliseconds (`0` = always play).
  final int minIntervalMs;

  /// Converts this effect metadata into a backend preload specification.
  SfxSpec toSpec() => SfxSpec(
    assetPath: assetPath,
    volume: volume,
    voices: voices,
    pitchJitter: pitchJitter,
  );
}

/// Manages Pipe Bloom's preloaded SFX pools and calm looping background music
/// while reacting immediately to [SettingsController] toggles and
/// [AppLifecycleState] changes.
class AudioService {
  /// Creates an [AudioService] bound to [settings].
  AudioService({
    required this._settings,
    AudioBackend? backend,
    DateTime Function()? clock,
  }) : _backend = backend ?? AudioplayersBackend(),
       _clock = clock ?? DateTime.now {
    _settings.addListener(_onSettingsChanged);
  }

  /// Path relative to `assets/` for the looping ambient background track.
  static const String bgmAssetPath = 'audio/bgm_garden_loop.wav';

  /// Calm volume level for background music so SFX stay crisp and prominent.
  static const double bgmVolume = 0.36;

  final SettingsController _settings;
  final AudioBackend _backend;
  final DateTime Function() _clock;
  final Map<SoundEffect, DateTime> _lastPlayedAt = {};

  bool _isInBackground = false;
  bool _isMusicActive = false;
  bool _hasStartedMusicOnce = false;
  bool _isSyncingMusic = false;
  bool _musicSyncPending = false;
  bool _disposed = false;

  /// Whether background music is currently playing.
  bool get isMusicPlaying => _isMusicActive;

  /// Whether the app is currently treated as backgrounded.
  bool get isInBackground => _isInBackground;

  /// Looks up the nearest [AudioService] from [context], returning `null` if
  /// absent (safe for isolated widget tests).
  static AudioService? maybeOf(BuildContext context) {
    try {
      return context.read<AudioService>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Preloads all SFX voice pools and starts background music if enabled.
  Future<void> initialize() async {
    if (_disposed) {
      return;
    }
    await Future.wait([
      _backend.preloadSfx([
        for (final effect in SoundEffect.values) effect.toSpec(),
      ]),
      _syncMusic(),
    ]);
  }

  /// Plays [effect] immediately if sound effects are enabled and the app is in
  /// the foreground.
  Future<void> playSfx(SoundEffect effect) async {
    if (_disposed || _isInBackground || !_settings.soundEnabled) {
      return;
    }
    if (effect.minIntervalMs > 0) {
      final now = _clock();
      final previous = _lastPlayedAt[effect];
      if (previous != null &&
          now.difference(previous).inMilliseconds < effect.minIntervalMs) {
        return;
      }
      _lastPlayedAt[effect] = now;
    }
    await _backend.playSfx(effect.assetPath, volume: effect.volume);
  }

  /// Plays the layered click + aqua surge phrase when rotating connects water.
  Future<void> playWaterConnected() => Future.wait([
    playSfx(SoundEffect.rotate),
    playSfx(SoundEffect.waterConnect),
  ]);

  /// Plays the layered click + floral sparkle phrase when a flower blooms.
  Future<void> playFlowerBloomed() => Future.wait([
    playSfx(SoundEffect.rotate),
    playSfx(SoundEffect.bloom),
  ]);

  /// Plays the seamless final-bloom + victory harp fanfare on level completion.
  Future<void> playLevelWon() => Future.wait([
    playSfx(SoundEffect.bloom),
    playSfx(SoundEffect.win),
  ]);

  /// Pauses music when the app leaves the foreground and resumes it on return
  /// (only when music is still enabled in settings).
  Future<void> handleLifecycleState(AppLifecycleState state) async {
    if (_disposed) {
      return;
    }

    switch (state) {
      case AppLifecycleState.resumed:
        _isInBackground = false;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _isInBackground = true;
    }
    await _syncMusic();
  }

  void _onSettingsChanged() {
    unawaited(_syncMusic());
  }

  Future<void> _syncMusic() async {
    if (_disposed) {
      return;
    }
    if (_isSyncingMusic) {
      _musicSyncPending = true;
      return;
    }

    _isSyncingMusic = true;
    try {
      do {
        _musicSyncPending = false;
        if (_disposed) {
          return;
        }

        final shouldPlay = _settings.musicEnabled && !_isInBackground;
        if (shouldPlay && !_isMusicActive) {
          _isMusicActive = true;
          if (_hasStartedMusicOnce) {
            await _backend.resumeMusic();
          } else {
            _hasStartedMusicOnce = true;
            await _backend.startMusic(bgmAssetPath, volume: bgmVolume);
          }
        } else if (!shouldPlay && _isMusicActive) {
          _isMusicActive = false;
          await _backend.pauseMusic();
        }
      } while (_musicSyncPending && !_disposed);
    } finally {
      _isSyncingMusic = false;
    }
  }

  /// Unsubscribes from settings and releases underlying audio players.
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _isMusicActive = false;
    _musicSyncPending = false;
    _lastPlayedAt.clear();
    _settings.removeListener(_onSettingsChanged);
    await _backend.dispose();
  }
}
