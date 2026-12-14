/// Cardinal edge directions of a grid tile in clockwise order.
enum Direction {
  /// Top edge (row - 1, col).
  up(-1, 0),

  /// Right edge (row, col + 1).
  right(0, 1),

  /// Bottom edge (row + 1, col).
  down(1, 0),

  /// Left edge (row, col - 1).
  left(0, -1);

  /// Creates a [Direction] with row and column step deltas.
  const Direction(this.dRow, this.dCol);

  /// Row delta when stepping one tile in this direction.
  final int dRow;

  /// Column delta when stepping one tile in this direction.
  final int dCol;

  /// Returns the opposite cardinal side (e.g. [up] <-> [down]).
  Direction get opposite => Direction.values[(index + 2) % 4];

  /// Rotates this direction clockwise by [steps] quarter-turns.
  Direction rotateClockwise([int steps = 1]) {
    final normalized = ((index + steps) % 4 + 4) % 4;
    return Direction.values[normalized];
  }
}
