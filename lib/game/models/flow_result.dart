import 'package:pipe_bloom/game/models/grid_pos.dart';

/// Immutable output of a water-flow traversal over a Pipe Bloom board.
class FlowResult {
  /// Creates a [FlowResult] with unmodifiable sets of [filledTiles] and
  /// [bloomedFlowers], optional BFS [flowDistances], and [totalFlowers].
  FlowResult({
    required Set<GridPos> filledTiles,
    required Set<GridPos> bloomedFlowers,
    required this.totalFlowers,
    Map<GridPos, int> flowDistances = const {},
  }) : filledTiles = Set<GridPos>.unmodifiable(filledTiles),
       bloomedFlowers = Set<GridPos>.unmodifiable(bloomedFlowers),
       flowDistances = Map<GridPos, int>.unmodifiable(flowDistances);

  /// All tile positions currently filled with water (including sources and
  /// bloomed flowers).
  final Set<GridPos> filledTiles;

  /// All flower tile positions currently reached by water.
  final Set<GridPos> bloomedFlowers;

  /// Shortest BFS hop distance from any source tile (`0` at sources).
  final Map<GridPos, int> flowDistances;

  /// Total number of flower tiles present on the board.
  final int totalFlowers;

  /// Returns `true` when there is at least one flower and all flowers bloomed.
  bool get isWon => totalFlowers > 0 && bloomedFlowers.length == totalFlowers;

  /// Returns `true` if the tile at [pos] currently holds water.
  bool isFilled(GridPos pos) => filledTiles.contains(pos);

  /// Returns `true` if the flower at [pos] has bloomed.
  bool isBloomed(GridPos pos) => bloomedFlowers.contains(pos);

  /// Returns the BFS distance from a water source for [pos], or `-1` if dry.
  int distanceAt(GridPos pos) => flowDistances[pos] ?? -1;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FlowResult &&
            other.totalFlowers == totalFlowers &&
            _setEquals(other.filledTiles, filledTiles) &&
            _setEquals(other.bloomedFlowers, bloomedFlowers) &&
            _mapEquals(other.flowDistances, flowDistances);
  }

  @override
  int get hashCode => Object.hash(
    totalFlowers,
    Object.hashAllUnordered(filledTiles),
    Object.hashAllUnordered(bloomedFlowers),
    Object.hashAllUnordered(flowDistances.entries),
  );

  @override
  String toString() {
    return 'FlowResult(filled: ${filledTiles.length}, '
        'bloomed: ${bloomedFlowers.length}/$totalFlowers, isWon: $isWon)';
  }
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  return a.length == b.length && a.containsAll(b);
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
