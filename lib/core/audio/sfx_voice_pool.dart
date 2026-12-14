import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Preload specification for a single sound effect's dedicated voice pool.
class SfxSpec {
  /// Creates an [SfxSpec].
  const SfxSpec({
    required this.assetPath,
    required this.volume,
    required this.voices,
    this.pitchJitter = 0,
  });

  /// Path relative to `assets/` (e.g. `audio/sfx_rotate.wav`).
  final String assetPath;

  /// Default playback volume (`0.0..1.0`).
  final double volume;

  /// Number of dedicated preloaded voices for overlapping playback.
  final int voices;

  /// Subtle symmetric playback-rate spread (e.g. `0.03` = ±3%) baked into
  /// voices at preload so rapid repeats sound organic at zero runtime cost.
  final double pitchJitter;

  /// Computes per-voice playback rates with non-monotonic organic spread.
  List<double> voiceRates() {
    final count = voices < 1 ? 1 : voices;
    if (count == 1 || pitchJitter <= 0) {
      return List<double>.filled(count, 1);
    }
    const pattern = <double>[0, 0.85, -0.75, 0.4, -1, 1];
    return List<double>.generate(
      count,
      (i) => 1 + pattern[i % pattern.length] * pitchJitter,
    );
  }
}

/// Round-robin pool of dedicated preloaded `SoundPool` voices for a single SFX.
///
/// Each voice stays permanently bound to one asset and serializes its own
/// `stop() -> resume()` replay cycle so rapid tap spamming can never race
/// `AudioPlayer.desiredState` or leave Android's `WrappedPlayer.playing` stuck
/// `true`.
class SfxVoicePool {
  /// Creates an [SfxVoicePool] backed by preloaded [voices].
  SfxVoicePool(this._voices);

  final List<SfxVoice> _voices;
  int _cursor = 0;

  /// Triggers the next available voice at [volume] (`0.0..1.0`).
  Future<void> play(double volume) {
    if (_voices.isEmpty) {
      return Future<void>.value();
    }

    var chosen = _cursor;
    for (var offset = 0; offset < _voices.length; offset++) {
      final idx = (_cursor + offset) % _voices.length;
      if (!_voices[idx].isBusy) {
        chosen = idx;
        break;
      }
    }
    _cursor = (chosen + 1) % _voices.length;
    return _voices[chosen].trigger(volume);
  }

  /// Releases every native `AudioPlayer` in this pool.
  Future<void> dispose() async {
    await Future.wait(_voices.map((v) => v.dispose()));
  }
}

/// Single preloaded low-latency voice with serialized replay.
class SfxVoice {
  /// Creates an [SfxVoice] wrapping an already-prepared [player].
  SfxVoice({
    required this.player,
    required double initialVolume,
  }) : _currentVolume = initialVolume;

  /// Underlying `AudioPlayer` permanently bound to one SFX asset.
  final AudioPlayer player;

  double _currentVolume;
  bool _hasPlayed = false;
  bool _disposed = false;
  int _inFlight = 0;
  Future<void> _queue = Future<void>.value();

  /// Whether a platform play command is currently in flight on this voice.
  bool get isBusy => _inFlight > 0;

  /// Plays this voice from the beginning at [volume].
  Future<void> trigger(double volume) {
    if (_disposed) {
      return Future<void>.value();
    }
    _inFlight++;
    final next = _queue.then((_) async {
      try {
        if (_disposed) {
          return;
        }
        if ((volume - _currentVolume).abs() > 0.005) {
          _currentVolume = volume;
          await player.setVolume(volume);
        }
        if (_hasPlayed) {
          // Resets Android WrappedPlayer.playing & streamId while keeping
          // the decoded SoundPool soundId loaded in RAM.
          await player.stop();
        }
        await player.resume();
        _hasPlayed = true;
      } on Object {
        // Safely ignore transient platform audio errors.
      } finally {
        _inFlight--;
      }
    });
    _queue = next;
    return next;
  }

  /// Marks this voice disposed and releases the underlying native player.
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    try {
      await player.dispose();
    } on Object {
      // Ignore cleanup errors on shutdown.
    }
  }
}
