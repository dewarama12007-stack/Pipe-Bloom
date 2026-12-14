/// Cross-platform deterministic 32-bit PRNG (Mulberry32).
///
/// Guarantees bit-for-bit identical level generation across Dart SDK versions,
/// platforms, and devices for any fixed integer seed.
class DeterministicRng {
  /// Creates a deterministic generator initialized with [seed].
  DeterministicRng(int seed) : _state = seed & 0xFFFFFFFF;

  int _state;

  /// Returns the next unsigned 32-bit integer in `[0, 0xFFFFFFFF]`.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var z = _state;
    z = _mul32(z ^ (z >>> 15), z | 1);
    z = (z ^ ((z + _mul32(z ^ (z >>> 7), z | 61)) & 0xFFFFFFFF)) & 0xFFFFFFFF;
    return (z ^ (z >>> 14)) & 0xFFFFFFFF;
  }

  /// Returns a pseudo-random integer in `[0, max)`.
  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError.value(max, 'max', 'Max must be positive.');
    }
    return nextUint32() % max;
  }

  /// Returns a pseudo-random double in `[0.0, 1.0)`.
  double nextDouble() => nextUint32() / 4294967296;

  /// Returns `true` with probability [probability] (`0.0`..`1.0`).
  bool nextBool([double probability = 0.5]) => nextDouble() < probability;

  /// Shuffles [items] in place using Fisher-Yates.
  void shuffle<T>(List<T> items) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = items[i];
      items[i] = items[j];
      items[j] = tmp;
    }
  }

  /// Picks one element uniformly at random from non-empty [items].
  T pick<T>(List<T> items) => items[nextInt(items.length)];

  static int _mul32(int a, int b) {
    final aLo = a & 0xFFFF;
    final aHi = (a >>> 16) & 0xFFFF;
    final bLo = b & 0xFFFF;
    final bHi = (b >>> 16) & 0xFFFF;
    return ((aLo * bLo) + (((aHi * bLo + aLo * bHi) & 0xFFFF) << 16)) &
        0xFFFFFFFF;
  }
}
