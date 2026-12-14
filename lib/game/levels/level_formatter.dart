import 'package:pipe_bloom/game/levels/level.dart';
import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/pipe_type.dart';
import 'package:pipe_bloom/game/models/tile.dart';

/// Formats a [Board] into a human-readable ASCII/Unicode grid for debugging
/// and level previews.
///
/// Locked intermediate pipes are enclosed in brackets `[x]`; sources are shown
/// as `S^`/`S>`/`Sv`/`S<` and flowers as `F^`/`F>`/`Fv`/`F<` (arrow indicates
/// the tile's open side).
String formatBoardPreview(Board board) {
  final buffer = StringBuffer();
  for (var r = 0; r < board.rows; r++) {
    final cells = <String>[];
    for (var c = 0; c < board.cols; c++) {
      cells.add(_formatTile(board.tileAt(r, c)));
    }
    buffer.writeln(cells.join(' '));
  }
  return buffer.toString().trimRight();
}

/// Formats a [Level] header alongside its scrambled starting board and solved
/// layout.
String formatLevelPreview(Level level) {
  final startBoard = level.toBoard();
  final solutionBoard = level.toSolutionBoard();
  final lockedPipes = startBoard.allTiles
      .where(
        (t) =>
            t.isLocked &&
            t.type != PipeType.source &&
            t.type != PipeType.flower,
      )
      .length;
  final decoyPipes = startBoard.allTiles
      .where(
        (t) =>
            t.type != PipeType.empty &&
            !level.solutionPositions.contains(t.pos),
      )
      .length;

  final buffer = StringBuffer()
    ..writeln(
      '=== Level ${level.id}: ${level.worldName} '
      '(${level.width}x${level.height}) ===',
    )
    ..writeln(
      'Flowers: ${startBoard.flowers.length} | '
      'Locked pipes: $lockedPipes | '
      'Decoys: $decoyPipes | '
      'Par moves: ${level.parMoves} | '
      'Seed: ${level.seed}',
    )
    ..writeln('Start (scrambled):')
    ..writeln(formatBoardPreview(startBoard))
    ..writeln('Solution:')
    ..writeln(formatBoardPreview(solutionBoard));
  return buffer.toString().trimRight();
}

String _formatTile(Tile tile) {
  const dirArrows = ['^', '>', 'v', '<'];
  final symbol = switch (tile.type) {
    PipeType.empty => '·',
    PipeType.straight => tile.rotation.isEven ? '│' : '─',
    PipeType.elbow => const ['└', '┌', '┐', '┘'][tile.rotation],
    PipeType.tee => const ['├', '┬', '┤', '┴'][tile.rotation],
    PipeType.cross => '┼',
    PipeType.source => 'S${dirArrows[tile.rotation]}',
    PipeType.flower => 'F${dirArrows[tile.rotation]}',
  };

  if (tile.type == PipeType.source || tile.type == PipeType.flower) {
    return symbol.padRight(3);
  }
  if (tile.isLocked) {
    return '[$symbol]';
  }
  return ' $symbol ';
}
