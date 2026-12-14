import 'package:pipe_bloom/game/models/direction.dart';
import 'package:pipe_bloom/game/models/grid_pos.dart';
import 'package:pipe_bloom/game/models/pipe_connections.dart';
import 'package:pipe_bloom/game/models/pipe_type.dart';

/// Immutable representation of a single cell on the Pipe Bloom board.
class Tile {
  /// Creates a [Tile] at ([row], [col]) with [type] and quarter-turn [rotation].
  ///
  /// [rotation] must be in `0..3` (representing 0°, 90°, 180°, 270° clockwise).
  const Tile({
    required this.type,
    required this.row,
    required this.col,
    this.rotation = 0,
    this.isLocked = false,
  }) : assert(
         rotation >= 0 && rotation <= 3,
         'Tile rotation must be between 0 and 3 inclusive.',
       );

  /// Functional pipe shape of this tile.
  final PipeType type;

  /// Clockwise quarter-turn rotation (`0..3`).
  final int rotation;

  /// Zero-based row coordinate on the board.
  final int row;

  /// Zero-based column coordinate on the board.
  final int col;

  /// Whether this tile is locked and cannot be rotated by the player.
  final bool isLocked;

  /// Grid position of this tile.
  GridPos get pos => GridPos(row, col);

  /// Open sides of this tile given its [type] and current [rotation].
  Set<Direction> get openDirections => openDirectionsFor(type, rotation);

  /// Whether tapping this tile produces a valid rotation move.
  bool get canRotate => !isLocked && type != PipeType.empty;

  /// Returns a new [Tile] rotated 90 degrees clockwise, or `this` if locked or
  /// empty.
  Tile rotatedClockwise() {
    if (!canRotate) {
      return this;
    }
    return copyWith(rotation: (rotation + 1) % 4);
  }

  /// Returns a copy of this tile with the provided fields replaced.
  Tile copyWith({
    PipeType? type,
    int? rotation,
    int? row,
    int? col,
    bool? isLocked,
  }) {
    return Tile(
      type: type ?? this.type,
      rotation: rotation ?? this.rotation,
      row: row ?? this.row,
      col: col ?? this.col,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Tile &&
            other.type == type &&
            other.rotation == rotation &&
            other.row == row &&
            other.col == col &&
            other.isLocked == isLocked;
  }

  @override
  int get hashCode => Object.hash(type, rotation, row, col, isLocked);

  @override
  String toString() {
    return 'Tile(type: $type, rot: $rotation, pos: ($row, $col), '
        'locked: $isLocked)';
  }
}
