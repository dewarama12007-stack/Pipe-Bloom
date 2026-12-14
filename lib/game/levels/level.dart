import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/grid_pos.dart';
import 'package:pipe_bloom/game/models/tile.dart';

/// Immutable definition of a single playable Pipe Bloom puzzle level.
class Level {
  /// Creates a validated, deeply unmodifiable [Level].
  factory Level({
    required int id,
    required int width,
    required int height,
    required List<List<Tile>> tiles,
    required int parMoves,
    required String worldName,
    required List<List<int>> solutionRotations,
    required Set<GridPos> solutionPositions,
    required int seed,
  }) {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'Level id must be positive.');
    }
    if (width <= 0 || height <= 0) {
      throw ArgumentError('Level dimensions must be positive.');
    }
    if (tiles.length != height || tiles.any((row) => row.length != width)) {
      throw ArgumentError('Tiles grid must match ${height}x$width.');
    }
    if (solutionRotations.length != height ||
        solutionRotations.any((row) => row.length != width)) {
      throw ArgumentError(
        'Solution rotations grid must match ${height}x$width.',
      );
    }
    if (parMoves < 0) {
      throw ArgumentError.value(parMoves, 'parMoves', 'Cannot be negative.');
    }

    final frozenTiles = List<List<Tile>>.unmodifiable([
      for (final row in tiles) List<Tile>.unmodifiable(row),
    ]);
    final frozenSolution = List<List<int>>.unmodifiable([
      for (final row in solutionRotations) List<int>.unmodifiable(row),
    ]);

    return Level._(
      id: id,
      width: width,
      height: height,
      tiles: frozenTiles,
      parMoves: parMoves,
      worldName: worldName,
      solutionRotations: frozenSolution,
      solutionPositions: Set<GridPos>.unmodifiable(solutionPositions),
      seed: seed,
    );
  }

  const Level._({
    required this.id,
    required this.width,
    required this.height,
    required this.tiles,
    required this.parMoves,
    required this.worldName,
    required this.solutionRotations,
    required this.solutionPositions,
    required this.seed,
  });

  /// Unique 1-based level identifier (`1..30`).
  final int id;

  /// Number of columns in the level grid.
  final int width;

  /// Number of rows in the level grid.
  final int height;

  /// Initial scrambled 2D tile grid (`height` rows x `width` columns).
  final List<List<Tile>> tiles;

  /// Minimum clockwise rotations required to align the generated solution.
  final int parMoves;

  /// Display name of the world this level belongs to.
  final String worldName;

  /// Target clockwise rotation (`0..3`) for every cell in the generated solution.
  final List<List<int>> solutionRotations;

  /// Grid positions belonging to the core solution tree (source to flowers).
  final Set<GridPos> solutionPositions;

  /// Fixed deterministic PRNG seed used to generate this level.
  final int seed;

  /// Zero-based world index (`0` = Spring Meadow, `1` = Lotus Pond, `2` = Sakura Hill).
  int get worldIndex => (id - 1) ~/ 10;

  /// 1-based level number within its world (`1..10`).
  int get levelInWorld => ((id - 1) % 10) + 1;

  /// Builds the starting [Board] from [tiles].
  Board toBoard() => Board(tiles);

  /// Builds the solved [Board] by applying [solutionRotations] to every tile.
  Board toSolutionBoard() {
    return Board([
      for (var r = 0; r < height; r++)
        [
          for (var c = 0; c < width; c++)
            tiles[r][c].copyWith(rotation: solutionRotations[r][c]),
        ],
    ]);
  }

  @override
  String toString() {
    return 'Level(#$id "$worldName", ${width}x$height, par: $parMoves)';
  }
}
