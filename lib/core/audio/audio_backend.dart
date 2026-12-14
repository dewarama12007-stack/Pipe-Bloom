import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:pipe_bloom/core/audio/sfx_voice_pool.dart';

export 'package:pipe_bloom/core/audio/sfx_voice_pool.dart' show SfxSpec;

/// Low-level audio playback abstraction allowing `AudioService` to run on
/// `audioplayers` in production and with deterministic fakes in tests.
abstract interface class AudioBackend {
  /// Preloads all [specs] into ready-to-play low-latency voice pools.
  Future<void> preloadSfx(List<SfxSpec> specs);

  /// Plays a short sound effect asset (relative to `assets/`, e.g. `audio/sfx_rotate.wav`).
  Future<void> playSfx(String assetPath, {required double volume});

  /// Starts looping background music from [assetPath] at [volume].
  Future<void> startMusic(String assetPath, {required double volume});

  /// Pauses currently playing background music.
  Future<void> pauseMusic();

  /// Resumes previously paused background music.
  Future<void> resumeMusic();

  /// Stops background music and resets playback position.
  Future<void> stopMusic();

  /// Releases native audio player resources.
  Future<void> dispose();
}

/// Production [AudioBackend] backed by the `audioplayers` plugin.
///
/// Android reliability guarantees:
/// - Every SFX owns a dedicated preloaded [SfxVoicePool] whose `AudioPlayer`
///   slots never switch sources mid-game (no `SoundPool` unload/reload stalls).
/// - Voice 0 of each asset is fully prepared before creating voices `1..N-1`,
///   preventing `audioplayers_android`'s parallel-load `soundId == null` bug.
/// - Disables `FramePositionUpdater` (`positionUpdater = null`) on every
///   player to avoid 60–120Hz `getCurrentPosition` IPC spam.
/// - Configures `AndroidAudioFocus.none` on SFX voices so sound effects layer
///   cleanly over the looping garden soundtrack without ducking or pausing BGM.
class AudioplayersBackend implements AudioBackend {
  /// Creates an [AudioplayersBackend].
  AudioplayersBackend();

  static final AudioContext _bgmContext = AudioContext(
    android: const AudioContextAndroid(
      usageType: AndroidUsageType.game,
    ),
  );

  static final AudioContext _sfxContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  final Map<String, SfxVoicePool> _readyPools = {};
  final Map<String, Future<SfxVoicePool?>> _poolFutures = {};

  AudioPlayer? _bgmPlayer;
  Future<void> _bgmQueue = Future<void>.value();
  bool _bgmConfigured = false;
  bool _bgmStarted = false;
  bool _disposed = false;

  @override
  Future<void> preloadSfx(List<SfxSpec> specs) async {
    if (_disposed || specs.isEmpty) {
      return;
    }
    // Pre-copy assets to AudioCache sequentially first to avoid concurrent
    // parent-directory creation races on cold start.
    for (final spec in specs) {
      if (_disposed) {
        return;
      }
      try {
        await AudioCache.instance.loadPath(spec.assetPath);
      } on Object {
        // Individual asset failures are handled safely per pool below.
      }
    }
    await Future.wait(specs.map(_ensurePool));
  }

  @override
  Future<void> playSfx(String assetPath, {required double volume}) async {
    if (_disposed) {
      return;
    }
    final ready = _readyPools[assetPath];
    if (ready != null) {
      await ready.play(volume);
      return;
    }

    final pool = await _ensurePool(
      SfxSpec(assetPath: assetPath, volume: volume, voices: 2),
    );
    if (_disposed || pool == null) {
      return;
    }
    await pool.play(volume);
  }

  @override
  Future<void> startMusic(String assetPath, {required double volume}) {
    return _enqueueBgm(() async {
      if (_disposed) {
        return;
      }
      final player = _bgmPlayer ??= (AudioPlayer()..positionUpdater = null);
      if (!_bgmConfigured) {
        await player.setAudioContext(_bgmContext);
        await player.setPlayerMode(PlayerMode.mediaPlayer);
        await player.setReleaseMode(ReleaseMode.loop);
        _bgmConfigured = true;
      }
      await player.setVolume(volume);
      await player.play(AssetSource(assetPath));
      _bgmStarted = true;
    });
  }

  @override
  Future<void> pauseMusic() {
    return _enqueueBgm(() async {
      if (_disposed || !_bgmStarted) {
        return;
      }
      await _bgmPlayer?.pause();
    });
  }

  @override
  Future<void> resumeMusic() {
    return _enqueueBgm(() async {
      if (_disposed || !_bgmStarted) {
        return;
      }
      await _bgmPlayer?.resume();
    });
  }

  @override
  Future<void> stopMusic() {
    return _enqueueBgm(() async {
      if (_disposed) {
        return;
      }
      _bgmStarted = false;
      await _bgmPlayer?.stop();
    });
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _bgmStarted = false;

    final pools = List<SfxVoicePool>.of(_readyPools.values);
    _readyPools.clear();
    _poolFutures.clear();

    try {
      await _bgmPlayer?.dispose();
    } on Object {
      // Ignore shutdown errors safely.
    }

    for (final pool in pools) {
      await pool.dispose();
    }
  }

  Future<SfxVoicePool?> _ensurePool(SfxSpec spec) {
    final existing = _poolFutures[spec.assetPath];
    if (existing != null) {
      return existing;
    }
    final future = _buildPool(spec);
    _poolFutures[spec.assetPath] = future;
    return future;
  }

  Future<SfxVoicePool?> _buildPool(SfxSpec spec) async {
    if (_disposed) {
      return null;
    }
    final created = <SfxVoice>[];
    try {
      await AudioCache.instance.loadPath(spec.assetPath);
      if (_disposed) {
        return null;
      }

      final rates = spec.voiceRates();

      // Prepare voice 0 FIRST until Android SoundPool finishes loading so
      // remaining voices safely reuse a valid non-null soundId.
      final primary = await _createPreparedVoice(
        assetPath: spec.assetPath,
        volume: spec.volume,
        playbackRate: rates[0],
      );
      if (primary == null) {
        return null;
      }
      created.add(primary);

      if (spec.voices > 1) {
        final extras = await Future.wait([
          for (var i = 1; i < spec.voices; i++)
            _createPreparedVoice(
              assetPath: spec.assetPath,
              volume: spec.volume,
              playbackRate: rates[i],
            ),
        ]);
        for (final voice in extras) {
          if (voice != null) {
            created.add(voice);
          }
        }
      }

      if (_disposed) {
        await Future.wait(created.map((v) => v.dispose()));
        return null;
      }

      final pool = SfxVoicePool(created);
      _readyPools[spec.assetPath] = pool;
      return pool;
    } on Object {
      await Future.wait(created.map((v) => v.dispose()));
      unawaited(_poolFutures.remove(spec.assetPath));
      return null;
    }
  }

  Future<SfxVoice?> _createPreparedVoice({
    required String assetPath,
    required double volume,
    required double playbackRate,
  }) async {
    if (_disposed) {
      return null;
    }
    final player = AudioPlayer()..positionUpdater = null;
    try {
      await player.setAudioContext(_sfxContext);
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(volume);
      if ((playbackRate - 1.0).abs() > 0.001) {
        await player.setPlaybackRate(playbackRate);
      }
      await player.setSource(AssetSource(assetPath));
      if (_disposed) {
        await player.dispose();
        return null;
      }
      return SfxVoice(player: player, initialVolume: volume);
    } on Object {
      try {
        await player.dispose();
      } on Object {
        // Ignore cleanup errors.
      }
      return null;
    }
  }

  Future<void> _enqueueBgm(Future<void> Function() action) {
    final next = _bgmQueue.then((_) async {
      try {
        await action();
      } on Object {
        // Safely ignore platform audio errors in unsupported environments.
      }
    });
    _bgmQueue = next;
    return next;
  }
}
