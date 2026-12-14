import 'package:pipe_bloom/game/models/direction.dart';
import 'package:pipe_bloom/game/models/pipe_type.dart';

/// Normalizes any quarter-turn rotation count into the canonical `0..3` range.
int normalizeRotation(int rotation) => ((rotation % 4) + 4) % 4;

/// Returns the unrotated (`rotation == 0`) open sides for [type].
Set<Direction> baseOpenDirections(PipeType type) {
  return switch (type) {
    PipeType.empty => const <Direction>{},
    PipeType.straight => const <Direction>{Direction.up, Direction.down},
    PipeType.elbow => const <Direction>{Direction.up, Direction.right},
    PipeType.tee => const <Direction>{
      Direction.up,
      Direction.right,
      Direction.down,
    },
    PipeType.cross => const <Direction>{
      Direction.up,
      Direction.right,
      Direction.down,
      Direction.left,
    },
    PipeType.source => const <Direction>{Direction.up},
    PipeType.flower => const <Direction>{Direction.up},
  };
}

/// Returns the unmodifiable set of open sides for a tile of [type] rotated
/// clockwise by [rotation] quarter-turns (`0` = 0°, `1` = 90°, `2` = 180°,
/// `3` = 270°).
Set<Direction> openDirectionsFor(PipeType type, int rotation) {
  final steps = normalizeRotation(rotation);
  final base = baseOpenDirections(type);
  if (base.isEmpty || steps == 0 || type == PipeType.cross) {
    return base;
  }

  return Set<Direction>.unmodifiable(
    base.map((direction) => direction.rotateClockwise(steps)),
  );
}

/// Returns the minimum number of clockwise quarter-turn taps (`0..3`) needed
/// for a tile of [type] at [fromRotation] to match the open sides of
/// [toRotation].
int minClockwiseRotationsToMatch(
  PipeType type,
  int fromRotation,
  int toRotation,
) {
  final from = normalizeRotation(fromRotation);
  final to = normalizeRotation(toRotation);
  return switch (type) {
    PipeType.empty || PipeType.cross => 0,
    PipeType.straight => from % 2 == to % 2 ? 0 : 1,
    PipeType.elbow ||
    PipeType.tee ||
    PipeType.source ||
    PipeType.flower => (to - from + 4) % 4,
  };
}
