import 'package:pipe_bloom/game/game.dart';

/// Feedback classification returned by `GameController.rotateTile` so the UI
/// can trigger exact audio SFX and haptic responses without engine coupling.
enum TileTapOutcome {
  /// Empty tile or already-won board (no feedback).
  ignored,

  /// Locked tile tapped (shake + medium haptic).
  locked,

  /// Rotatable pipe spun without newly connecting water.
  rotated,

  /// Pipe rotation connected water to at least one newly filled tile.
  waterConnected,

  /// Pipe rotation bloomed at least one new flower (level not yet won).
  flowerBloomed,

  /// Pipe rotation bloomed the final flower and won the level.
  levelWon,
}

/// Immutable UI snapshot for a single board tile.
///
/// Held inside a per-cell `ValueNotifier<TileRenderState>` so rotating a tile
/// or changing water flow rebuilds ONLY the tiles whose visual state changed.
class TileRenderState {
  /// Creates a [TileRenderState].
  const TileRenderState({
    required this.tile,
    required this.visualTurns,
    required this.isFilled,
    required this.isBloomed,
    required this.flowDelayMs,
    required this.isHinted,
    required this.lockedTapTick,
  });

  /// Pure Dart tile data (type, canonical rotation `0..3`, coordinates, lock).
  final Tile tile;

  /// Cumulative quarter-turn count passed to `AnimatedRotation` (`turns = visualTurns * 0.25`)
  /// so wrapping from rotation `3` -> `0` always rotates +90° clockwise.
  final int visualTurns;

  /// Whether water currently fills this tile.
  final bool isFilled;

  /// Whether this flower tile has bloomed.
  final bool isBloomed;

  /// Staggered water arrival delay in milliseconds when newly filled.
  final int flowDelayMs;

  /// Whether this tile is currently highlighted by the Hint button.
  final bool isHinted;

  /// Monotonic counter incremented when a locked tile is tapped to trigger shake.
  final int lockedTapTick;

  /// Returns a copy with selected fields replaced.
  TileRenderState copyWith({
    Tile? tile,
    int? visualTurns,
    bool? isFilled,
    bool? isBloomed,
    int? flowDelayMs,
    bool? isHinted,
    int? lockedTapTick,
  }) {
    return TileRenderState(
      tile: tile ?? this.tile,
      visualTurns: visualTurns ?? this.visualTurns,
      isFilled: isFilled ?? this.isFilled,
      isBloomed: isBloomed ?? this.isBloomed,
      flowDelayMs: flowDelayMs ?? this.flowDelayMs,
      isHinted: isHinted ?? this.isHinted,
      lockedTapTick: lockedTapTick ?? this.lockedTapTick,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TileRenderState &&
            other.tile == tile &&
            other.visualTurns == visualTurns &&
            other.isFilled == isFilled &&
            other.isBloomed == isBloomed &&
            other.flowDelayMs == flowDelayMs &&
            other.isHinted == isHinted &&
            other.lockedTapTick == lockedTapTick;
  }

  @override
  int get hashCode => Object.hash(
    tile,
    visualTurns,
    isFilled,
    isBloomed,
    flowDelayMs,
    isHinted,
    lockedTapTick,
  );
}
