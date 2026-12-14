import 'package:pipe_bloom/game/levels/level.dart';
import 'package:pipe_bloom/game/levels/level_generator.dart';
import 'package:pipe_bloom/game/levels/level_spec.dart';

/// Deterministic catalog of all 30 Pipe Bloom levels across 3 worlds.
abstract final class LevelCatalog {
  /// Total number of levels shipped offline.
  static const int totalLevels = 30;

  /// Number of levels per world.
  static const int levelsPerWorld = 10;

  /// Fixed blueprints for levels 1..30 with gradual difficulty progression.
  static const List<LevelSpec> specs = [
    // World 1: Spring Meadow (Levels 1-10, 4x4 to 5x5)
    LevelSpec(id: 1, worldName: WorldNames.springMeadow, width: 4, height: 4, flowerCount: 1, lockedPipeCount: 0, decoyDensity: 0.15, minSolutionTiles: 7, seed: 10103),
    LevelSpec(id: 2, worldName: WorldNames.springMeadow, width: 4, height: 4, flowerCount: 1, lockedPipeCount: 0, decoyDensity: 0.2, minSolutionTiles: 8, seed: 10211),
    LevelSpec(id: 3, worldName: WorldNames.springMeadow, width: 4, height: 4, flowerCount: 1, lockedPipeCount: 0, decoyDensity: 0.25, minSolutionTiles: 9, seed: 10337),
    LevelSpec(id: 4, worldName: WorldNames.springMeadow, width: 4, height: 4, flowerCount: 2, lockedPipeCount: 0, decoyDensity: 0.3, minSolutionTiles: 9, seed: 10459),
    LevelSpec(id: 5, worldName: WorldNames.springMeadow, width: 4, height: 4, flowerCount: 2, lockedPipeCount: 1, decoyDensity: 0.35, minSolutionTiles: 10, seed: 10589),
    LevelSpec(id: 6, worldName: WorldNames.springMeadow, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 1, decoyDensity: 0.35, minSolutionTiles: 13, seed: 10691),
    LevelSpec(id: 7, worldName: WorldNames.springMeadow, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 1, decoyDensity: 0.4, minSolutionTiles: 14, seed: 10831),
    LevelSpec(id: 8, worldName: WorldNames.springMeadow, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 1, decoyDensity: 0.45, minSolutionTiles: 15, seed: 10949),
    LevelSpec(id: 9, worldName: WorldNames.springMeadow, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 2, decoyDensity: 0.45, minSolutionTiles: 15, seed: 11069),
    LevelSpec(id: 10, worldName: WorldNames.springMeadow, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 2, decoyDensity: 0.5, minSolutionTiles: 16, seed: 11197),

    // World 2: Lotus Pond (Levels 11-20, 5x5 to 6x6)
    LevelSpec(id: 11, worldName: WorldNames.lotusPond, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 2, decoyDensity: 0.55, minSolutionTiles: 15, seed: 20113),
    LevelSpec(id: 12, worldName: WorldNames.lotusPond, width: 5, height: 5, flowerCount: 2, lockedPipeCount: 2, decoyDensity: 0.55, minSolutionTiles: 16, seed: 20233),
    LevelSpec(id: 13, worldName: WorldNames.lotusPond, width: 5, height: 5, flowerCount: 3, lockedPipeCount: 2, decoyDensity: 0.6, minSolutionTiles: 16, seed: 20359),
    LevelSpec(id: 14, worldName: WorldNames.lotusPond, width: 5, height: 5, flowerCount: 3, lockedPipeCount: 2, decoyDensity: 0.6, minSolutionTiles: 17, seed: 20483),
    LevelSpec(id: 15, worldName: WorldNames.lotusPond, width: 5, height: 5, flowerCount: 3, lockedPipeCount: 2, decoyDensity: 0.65, minSolutionTiles: 17, seed: 20611),
    LevelSpec(id: 16, worldName: WorldNames.lotusPond, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 2, decoyDensity: 0.65, minSolutionTiles: 21, seed: 20747),
    LevelSpec(id: 17, worldName: WorldNames.lotusPond, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 2, decoyDensity: 0.7, minSolutionTiles: 22, seed: 20879),
    LevelSpec(id: 18, worldName: WorldNames.lotusPond, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 3, decoyDensity: 0.7, minSolutionTiles: 23, seed: 21011),
    LevelSpec(id: 19, worldName: WorldNames.lotusPond, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 3, decoyDensity: 0.75, minSolutionTiles: 24, seed: 21143),
    LevelSpec(id: 20, worldName: WorldNames.lotusPond, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 3, decoyDensity: 0.75, minSolutionTiles: 24, seed: 21277),

    // World 3: Sakura Hill (Levels 21-30, 6x6 to 7x7)
    LevelSpec(id: 21, worldName: WorldNames.sakuraHill, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 3, decoyDensity: 0.75, minSolutionTiles: 23, seed: 30133),
    LevelSpec(id: 22, worldName: WorldNames.sakuraHill, width: 6, height: 6, flowerCount: 3, lockedPipeCount: 3, decoyDensity: 0.8, minSolutionTiles: 24, seed: 30269),
    LevelSpec(id: 23, worldName: WorldNames.sakuraHill, width: 6, height: 6, flowerCount: 4, lockedPipeCount: 3, decoyDensity: 0.8, minSolutionTiles: 24, seed: 30403),
    LevelSpec(id: 24, worldName: WorldNames.sakuraHill, width: 6, height: 6, flowerCount: 4, lockedPipeCount: 3, decoyDensity: 0.85, minSolutionTiles: 25, seed: 30539),
    LevelSpec(id: 25, worldName: WorldNames.sakuraHill, width: 6, height: 6, flowerCount: 4, lockedPipeCount: 3, decoyDensity: 0.85, minSolutionTiles: 25, seed: 30677),
    LevelSpec(id: 26, worldName: WorldNames.sakuraHill, width: 7, height: 7, flowerCount: 4, lockedPipeCount: 3, decoyDensity: 0.85, minSolutionTiles: 30, seed: 30817),
    LevelSpec(id: 27, worldName: WorldNames.sakuraHill, width: 7, height: 7, flowerCount: 4, lockedPipeCount: 4, decoyDensity: 0.9, minSolutionTiles: 31, seed: 30949),
    LevelSpec(id: 28, worldName: WorldNames.sakuraHill, width: 7, height: 7, flowerCount: 4, lockedPipeCount: 4, decoyDensity: 0.9, minSolutionTiles: 32, seed: 31091),
    LevelSpec(id: 29, worldName: WorldNames.sakuraHill, width: 7, height: 7, flowerCount: 5, lockedPipeCount: 4, decoyDensity: 0.92, minSolutionTiles: 33, seed: 31231),
    LevelSpec(id: 30, worldName: WorldNames.sakuraHill, width: 7, height: 7, flowerCount: 5, lockedPipeCount: 4, decoyDensity: 0.95, minSolutionTiles: 34, seed: 31379),
  ];

  static final List<Level> _cachedLevels = List<Level>.unmodifiable(
    specs.map(LevelGenerator.generate),
  );

  /// All 30 deterministically generated levels in ascending id order (`1..30`).
  static List<Level> get allLevels => _cachedLevels;

  /// Returns the [Level] with 1-based [id] (`1..30`).
  static Level byId(int id) {
    if (id < 1 || id > totalLevels) {
      throw RangeError.range(id, 1, totalLevels, 'id');
    }
    return _cachedLevels[id - 1];
  }

  /// Returns the 10 levels belonging to [worldName].
  static List<Level> forWorld(String worldName) {
    return List<Level>.unmodifiable(
      _cachedLevels.where((level) => level.worldName == worldName),
    );
  }
}
