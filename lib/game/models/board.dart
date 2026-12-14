import 'package:pipe_bloom/game/models/grid_pos.dart';
import 'package:pipe_bloom/game/models/pipe_connections.dart';
import 'package:pipe_bloom/game/models/pipe_type.dart';
import 'package:pipe_bloom/game/models/tile.dart';

/// Immutable rectangular grid of [Tile]s representing a Pipe Bloom puzzle board.
class Board {
  /// Creates a validated, deeply unmodifiable [Board] from a 2D [tiles] grid.
  ///
  /// Throws an [ArgumentError] if the grid is empty, jagged, or if any tile's
  /// `(row, col)` does not match its position in [tiles].
  factory Board(List<List<Tile>> tiles) {
    if (tiles.isEmpty || tiles.first.isEmpty) {
      throw ArgumentError('Board must have at least one row and one column.');
    }

    final rowCount = tiles.length;
    final colCount = tiles.first.length;
    final frozenRows = <List<Tile>>[];

    for (var r = 0; r < rowCount; r++) {
      final row = tiles[r];
      if (row.length != colCount) {
        throw ArgumentError(
          'Board rows must have equal length (expected $colCount, '
          'got ${row.length} at row $r).',
        );
      }

      for (var c = 0; c < colCount; c++) {
        final tile = row[c];
        if (tile.row != r || tile.col != c) {
          throw ArgumentError(
            'Tile at [$r][$c] has mismatched coordinates '
            '(${tile.row}, ${tile.col}).',
          );
        }
      }

      frozenRows.add(List<Tile>.unmodifiable(row));
    }

    return Board._(
      List<List<Tile>>.unmodifiable(frozenRows),
      rowCount,
      colCount,
    );
  }

  const Board._(this.grid, this.rows, this.cols);

  /// Unmodifiable 2D grid indexed as `grid[row][col]`.
  final List<List<Tile>> grid;

  /// Number of rows in the board.
  final int rows;

  /// Number of columns in the board.
  final int cols;

  /// Total number of tiles on the board.
  int get tileCount => rows * cols;

  /// Returns `true` if ([row], [col]) lies within the board bounds.
  bool isInBounds(int row, int col) {
    return row >= 0 && row < rows && col >= 0 && col < cols;
  }

  /// Returns `true` if [pos] lies within the board bounds.
  bool containsPos(GridPos pos) => isInBounds(pos.row, pos.col);

  /// Returns the [Tile] at ([row], [col]).
  ///
  /// Throws a [RangeError] if ([row], [col]) is out of bounds.
  Tile tileAt(int row, int col) {
    if (!isInBounds(row, col)) {
      throw RangeError(
        'Position ($row, $col) is out of bounds for ${rows}x$cols board.',
      );
    }
    return grid[row][col];
  }

  /// Returns the [Tile] at [pos], or `null` if [pos] is out of bounds.
  Tile? maybeTileAt(GridPos pos) {
    if (!containsPos(pos)) {
      return null;
    }
    return grid[pos.row][pos.col];
  }

  /// Iterates over every tile on the board in row-major order.
  Iterable<Tile> get allTiles sync* {
    for (final row in grid) {
      for (final tile in row) {
        yield tile;
      }
    }
  }

  /// All water source tiles on the board.
  List<Tile> get sources => [
    for (final tile in allTiles)
      if (tile.type == PipeType.source) tile,
  ];

  /// All flower bud tiles on the board.
  List<Tile> get flowers => [
    for (final tile in allTiles)
      if (tile.type == PipeType.flower) tile,
  ];

  /// Returns a new [Board] with the tile at ([row], [col]) rotated 90 degrees
  /// clockwise.
  ///
  /// Returns `this` unchanged if the tile is locked or empty.
  Board rotateTile(int row, int col) {
    final target = tileAt(row, col);
    if (!target.canRotate) {
      return this;
    }
    return _replaceTile(row, col, target.rotatedClockwise());
  }

  /// Returns a new [Board] with the tile at ([row], [col]) set to [rotation]
  /// (normalized to `0..3`), used for restoring state during undo.
  Board withTileRotation(int row, int col, int rotation) {
    final target = tileAt(row, col);
    final normalized = normalizeRotation(rotation);
    if (target.rotation == normalized) {
      return this;
    }
    return _replaceTile(row, col, target.copyWith(rotation: normalized));
  }

  Board _replaceTile(int row, int col, Tile replacement) {
    final updatedRow = List<Tile>.of(grid[row]);
    updatedRow[col] = replacement;

    final updatedGrid = List<List<Tile>>.of(grid);
    updatedGrid[row] = List<Tile>.unmodifiable(updatedRow);

    return Board._(List<List<Tile>>.unmodifiable(updatedGrid), rows, cols);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Board || other.rows != rows || other.cols != cols) {
      return false;
    }
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (grid[r][c] != other.grid[r][c]) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    rows,
    cols,
    Object.hashAll(allTiles),
  );

  @override
  String toString() => 'Board(${rows}x$cols)';
}
