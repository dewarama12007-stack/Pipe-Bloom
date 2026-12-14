/// Immutable snapshot of a single player rotation move for unlimited undo.
class MoveRecord {
  /// Creates a [MoveRecord] capturing the tile coordinates, prior/next
  /// rotations, and move count before the rotation occurred.
  const MoveRecord({
    required this.row,
    required this.col,
    required this.previousRotation,
    required this.newRotation,
    required this.previousMoves,
  });

  /// Row index of the rotated tile.
  final int row;

  /// Column index of the rotated tile.
  final int col;

  /// Tile rotation (`0..3`) before the move.
  final int previousRotation;

  /// Tile rotation (`0..3`) after the move.
  final int newRotation;

  /// Move counter value before the move.
  final int previousMoves;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MoveRecord &&
            other.row == row &&
            other.col == col &&
            other.previousRotation == previousRotation &&
            other.newRotation == newRotation &&
            other.previousMoves == previousMoves;
  }

  @override
  int get hashCode => Object.hash(
    row,
    col,
    previousRotation,
    newRotation,
    previousMoves,
  );

  @override
  String toString() {
    return 'MoveRecord(pos: ($row, $col), $previousRotation -> $newRotation, '
        'prevMoves: $previousMoves)';
  }
}
