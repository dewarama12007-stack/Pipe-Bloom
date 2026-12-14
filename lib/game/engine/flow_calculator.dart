import 'dart:collection';

import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/flow_result.dart';
import 'package:pipe_bloom/game/models/grid_pos.dart';
import 'package:pipe_bloom/game/models/pipe_type.dart';

/// Pure Dart BFS water-flow solver for Pipe Bloom boards.
abstract final class FlowCalculator {
  /// Computes all water-filled tiles, bloomed flowers, and BFS hop distances
  /// starting from every [PipeType.source] tile on [board].
  ///
  /// Water traverses from a tile to an adjacent tile only when BOTH tiles have
  /// mutually matching open sides (i.e., `current` opens toward `direction` and
  /// `neighbor` opens toward `direction.opposite`).
  ///
  /// Time complexity: `O(R * C)` for an `R x C` board, since each tile is
  /// enqueued at most once and checks at most 4 cardinal neighbors.
  static FlowResult calculate(Board board) {
    final visited = <GridPos>{};
    final distances = <GridPos, int>{};
    final bloomedFlowers = <GridPos>{};
    final queue = Queue<GridPos>();
    var totalFlowers = 0;

    for (final tile in board.allTiles) {
      if (tile.type == PipeType.flower) {
        totalFlowers++;
      } else if (tile.type == PipeType.source) {
        final pos = tile.pos;
        if (visited.add(pos)) {
          distances[pos] = 0;
          queue.add(pos);
        }
      }
    }

    while (queue.isNotEmpty) {
      final currentPos = queue.removeFirst();
      final currentTile = board.tileAt(currentPos.row, currentPos.col);
      final nextDistance = distances[currentPos]! + 1;

      if (currentTile.type == PipeType.flower) {
        bloomedFlowers.add(currentPos);
      }

      for (final direction in currentTile.openDirections) {
        final neighborPos = currentPos.step(direction);
        if (visited.contains(neighborPos)) {
          continue;
        }

        final neighborTile = board.maybeTileAt(neighborPos);
        if (neighborTile == null) {
          continue;
        }

        if (neighborTile.openDirections.contains(direction.opposite)) {
          visited.add(neighborPos);
          distances[neighborPos] = nextDistance;
          queue.add(neighborPos);
        }
      }
    }

    return FlowResult(
      filledTiles: visited,
      bloomedFlowers: bloomedFlowers,
      flowDistances: distances,
      totalFlowers: totalFlowers,
    );
  }

  /// Returns `true` when every flower on [board] is reached by water.
  static bool isWon(Board board) => calculate(board).isWon;
}
