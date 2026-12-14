import 'dart:collection';

import 'package:pipe_bloom/game/engine/flow_calculator.dart';
import 'package:pipe_bloom/game/levels/level.dart';
import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/grid_pos.dart';
import 'package:pipe_bloom/game/models/pipe_connections.dart';

/// Recommendation for one tile the player should rotate toward solving a level.
class LevelHint {
  /// Creates a [LevelHint] pointing to [pos].
  const LevelHint({
    required this.pos,
    required this.targetRotation,
    required this.rotationsNeeded,
  });

  /// Grid position of the recommended tile to tap.
  final GridPos pos;

  /// Target clockwise rotation (`0..3`) in the generated solution.
  final int targetRotation;

  /// Minimum clockwise quarter-turn taps (`1..3`) needed to align this tile.
  final int rotationsNeeded;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LevelHint &&
            other.pos == pos &&
            other.targetRotation == targetRotation &&
            other.rotationsNeeded == rotationsNeeded;
  }

  @override
  int get hashCode => Object.hash(pos, targetRotation, rotationsNeeded);

  @override
  String toString() {
    return 'LevelHint(pos: $pos, targetRot: $targetRotation, '
        'turns: $rotationsNeeded)';
  }
}

/// Returns one misaligned solution tile to rotate next, or `null` if [board]
/// is already solved.
///
/// Prioritizes the misaligned tile closest to the water source along the
/// solution path so rotating it visibly extends flowing water immediately.
LevelHint? findHint(Level level, Board board) {
  if (FlowCalculator.isWon(board)) {
    return null;
  }

  final solutionBoard = level.toSolutionBoard();
  final visited = <GridPos>{};
  final queue = Queue<GridPos>();

  for (final source in solutionBoard.sources) {
    if (visited.add(source.pos)) {
      queue.add(source.pos);
    }
  }

  while (queue.isNotEmpty) {
    final pos = queue.removeFirst();
    final currentTile = board.tileAt(pos.row, pos.col);
    final solRot = level.solutionRotations[pos.row][pos.col];

    if (currentTile.canRotate) {
      final turns = minClockwiseRotationsToMatch(
        currentTile.type,
        currentTile.rotation,
        solRot,
      );
      if (turns > 0) {
        return LevelHint(
          pos: pos,
          targetRotation: solRot,
          rotationsNeeded: turns,
        );
      }
    }

    final solTile = solutionBoard.tileAt(pos.row, pos.col);
    for (final dir in solTile.openDirections) {
      final neighborPos = pos.step(dir);
      if (visited.contains(neighborPos)) {
        continue;
      }
      final neighbor = solutionBoard.maybeTileAt(neighborPos);
      if (neighbor != null &&
          level.solutionPositions.contains(neighborPos) &&
          neighbor.openDirections.contains(dir.opposite)) {
        visited.add(neighborPos);
        queue.add(neighborPos);
      }
    }
  }

  return null;
}
