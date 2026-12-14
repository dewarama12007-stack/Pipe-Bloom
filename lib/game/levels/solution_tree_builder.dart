import 'package:pipe_bloom/game/levels/deterministic_rng.dart';
import 'package:pipe_bloom/game/levels/level_spec.dart';
import 'package:pipe_bloom/game/models/direction.dart';
import 'package:pipe_bloom/game/models/grid_pos.dart';

/// Pruned spanning tree connecting a single degree-1 source to all flowers.
class SolutionTree {
  /// Creates a [SolutionTree].
  const SolutionTree({
    required this.sourcePos,
    required this.flowers,
    required this.kept,
    required this.edges,
  });

  /// Water source coordinate (guaranteed degree 1 in [edges]).
  final GridPos sourcePos;

  /// Selected flower bud coordinates (each guaranteed degree 1 in [edges]).
  final Set<GridPos> flowers;

  /// All coordinates in the minimal subtree connecting [sourcePos] to [flowers].
  final Set<GridPos> kept;

  /// Mutual tree edge directions required at each coordinate in [kept].
  final Map<GridPos, Set<Direction>> edges;
}

/// Builds organic, winding spanning trees pruned to connect source to flowers.
abstract final class SolutionTreeBuilder {
  /// Attempts to construct a [SolutionTree] satisfying [spec.flowerCount].
  ///
  /// Returns `null` if the generated spanning tree has fewer valid leaves than
  /// [spec.flowerCount].
  static SolutionTree? build(
    LevelSpec spec,
    DeterministicRng rng,
    double branchRate,
  ) {
    final sourcePos = _pickSourcePos(spec.width, spec.height, rng);
    final sourceNeighbors = _inBoundsNeighbors(
      sourcePos,
      spec.width,
      spec.height,
    );
    final entryPos = rng.pick(sourceNeighbors);

    final parent = <GridPos, GridPos?>{sourcePos: null, entryPos: sourcePos};
    final depth = <GridPos, int>{sourcePos: 0, entryPos: 1};
    final children = <GridPos, List<GridPos>>{
      sourcePos: [entryPos],
      entryPos: <GridPos>[],
    };
    final active = <GridPos>[entryPos];

    while (active.isNotEmpty) {
      final pickIndex = rng.nextBool(branchRate)
          ? rng.nextInt(active.length)
          : active.length - 1;
      final current = active[pickIndex];
      final unvisited = _inBoundsNeighbors(
        current,
        spec.width,
        spec.height,
      ).where((pos) => !parent.containsKey(pos)).toList();

      if (unvisited.isEmpty) {
        active.removeAt(pickIndex);
        continue;
      }

      final next = rng.pick(unvisited);
      parent[next] = current;
      depth[next] = depth[current]! + 1;
      children[current]!.add(next);
      children[next] = <GridPos>[];
      active.add(next);
    }

    final leaves = [
      for (final entry in children.entries)
        if (entry.key != sourcePos &&
            entry.value.isEmpty &&
            (depth[entry.key] ?? 0) >= 2)
          entry.key,
    ];
    if (leaves.length < spec.flowerCount) {
      return null;
    }

    final flowers = _selectSpreadFlowers(leaves, depth, spec.flowerCount, rng);
    final kept = <GridPos>{sourcePos};
    final edges = <GridPos, Set<Direction>>{};

    for (final flower in flowers) {
      var cursor = flower;
      while (cursor != sourcePos) {
        kept.add(cursor);
        final prev = parent[cursor]!;
        kept.add(prev);
        _addEdge(edges, prev, cursor);
        cursor = prev;
      }
    }

    return SolutionTree(
      sourcePos: sourcePos,
      flowers: flowers,
      kept: kept,
      edges: edges,
    );
  }

  static GridPos _pickSourcePos(int width, int height, DeterministicRng rng) {
    final perimeter = <GridPos>[
      for (var r = 0; r < height; r++) GridPos(r, 0),
      for (var c = 1; c < width; c++) GridPos(0, c),
      for (var r = 1; r < height; r++) GridPos(r, width - 1),
      for (var c = 1; c < width - 1; c++) GridPos(height - 1, c),
    ];
    return rng.pick(perimeter);
  }

  static List<GridPos> _inBoundsNeighbors(GridPos pos, int width, int height) {
    return [
      for (final dir in Direction.values)
        if (pos.row + dir.dRow >= 0 &&
            pos.row + dir.dRow < height &&
            pos.col + dir.dCol >= 0 &&
            pos.col + dir.dCol < width)
          pos.step(dir),
    ];
  }

  static Set<GridPos> _selectSpreadFlowers(
    List<GridPos> leaves,
    Map<GridPos, int> depth,
    int count,
    DeterministicRng rng,
  ) {
    final pool = List<GridPos>.of(leaves);
    rng.shuffle(pool);
    pool.sort((a, b) => (depth[b] ?? 0).compareTo(depth[a] ?? 0));

    final chosen = <GridPos>[pool.removeAt(0)];
    while (chosen.length < count && pool.isNotEmpty) {
      var bestIdx = 0;
      var bestScore = -1.0;
      for (var i = 0; i < pool.length; i++) {
        final candidate = pool[i];
        var minDist = 1 << 20;
        for (final existing in chosen) {
          final dist =
              (candidate.row - existing.row).abs() +
              (candidate.col - existing.col).abs();
          if (dist < minDist) {
            minDist = dist;
          }
        }
        final score = minDist * 2 + (depth[candidate] ?? 0) * 0.5;
        if (score > bestScore) {
          bestScore = score;
          bestIdx = i;
        }
      }
      chosen.add(pool.removeAt(bestIdx));
    }
    return chosen.toSet();
  }

  static void _addEdge(
    Map<GridPos, Set<Direction>> edges,
    GridPos a,
    GridPos b,
  ) {
    final dir = Direction.values.firstWhere((d) => a.step(d) == b);
    edges.putIfAbsent(a, () => <Direction>{}).add(dir);
    edges.putIfAbsent(b, () => <Direction>{}).add(dir.opposite);
  }
}
