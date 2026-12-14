import 'package:pipe_bloom/game/models/direction.dart';

/// Immutable `(row, col)` coordinate on a Pipe Bloom board.
class GridPos {
  /// Creates a grid position at ([row], [col]).
  const GridPos(this.row, this.col);

  /// Zero-based row index (top to bottom).
  final int row;

  /// Zero-based column index (left to right).
  final int col;

  /// Returns the adjacent coordinate reached by moving one tile in [direction].
  GridPos step(Direction direction) {
    return GridPos(row + direction.dRow, col + direction.dCol);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GridPos && other.row == row && other.col == col;
  }

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'GridPos($row, $col)';
}
