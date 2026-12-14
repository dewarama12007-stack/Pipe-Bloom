/// Canonical display names for the three Pipe Bloom worlds.
abstract final class WorldNames {
  /// World 1 (Levels 1–10): 4x4 to 5x5 grids.
  static const String springMeadow = 'Spring Meadow';

  /// World 2 (Levels 11–20): 5x5 to 6x6 grids.
  static const String lotusPond = 'Lotus Pond';

  /// World 3 (Levels 21–30): 6x6 to 7x7 grids.
  static const String sakuraHill = 'Sakura Hill';

  /// Ordered list of all worlds.
  static const List<String> all = [
    springMeadow,
    lotusPond,
    sakuraHill,
  ];
}

/// Blueprint parameters controlling deterministic generation of a single level.
class LevelSpec {
  /// Creates a [LevelSpec] describing dimensions, complexity, and seed.
  const LevelSpec({
    required this.id,
    required this.worldName,
    required this.width,
    required this.height,
    required this.flowerCount,
    required this.lockedPipeCount,
    required this.decoyDensity,
    required this.minSolutionTiles,
    required this.seed,
  });

  /// 1-based level number.
  final int id;

  /// Display name of the containing world.
  final String worldName;

  /// Grid width (columns).
  final int width;

  /// Grid height (rows).
  final int height;

  /// Number of flower buds to connect from the source.
  final int flowerCount;

  /// Number of intermediate solution pipes locked in place as structural anchors.
  final int lockedPipeCount;

  /// Fraction (`0.0`..`1.0`) of non-solution tiles filled with decoy pipes.
  final double decoyDensity;

  /// Minimum number of tiles required in the pruned source-to-flowers tree.
  final int minSolutionTiles;

  /// Fixed deterministic seed for reproducible generation.
  final int seed;
}
