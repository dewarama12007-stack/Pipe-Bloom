import 'package:pipe_bloom/game/engine/flow_calculator.dart';
import 'package:pipe_bloom/game/levels/deterministic_rng.dart';
import 'package:pipe_bloom/game/levels/level.dart';
import 'package:pipe_bloom/game/levels/level_spec.dart';
import 'package:pipe_bloom/game/levels/solution_tree_builder.dart';
import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/direction.dart';
import 'package:pipe_bloom/game/models/grid_pos.dart';
import 'package:pipe_bloom/game/models/pipe_connections.dart';
import 'package:pipe_bloom/game/models/pipe_type.dart';
import 'package:pipe_bloom/game/models/tile.dart';

/// Pure Dart generator that builds deterministic, guaranteed-solvable levels.
abstract final class LevelGenerator {
  static const int _maxAttempts = 64;

  /// Generates a solvable [Level] matching [spec] using its fixed seed.
  static Level generate(LevelSpec spec) {
    final rng = DeterministicRng(spec.seed);
    SolutionTree? bestFallback;

    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final branchRate = _branchRateFor(spec.flowerCount, attempt);
      final tree = SolutionTreeBuilder.build(spec, rng, branchRate);
      if (tree == null) {
        continue;
      }

      if (bestFallback == null ||
          tree.kept.length > bestFallback.kept.length) {
        bestFallback = tree;
      }

      if (tree.kept.length < spec.minSolutionTiles &&
          attempt < _maxAttempts - 8) {
        continue;
      }

      final level = _assembleLevel(spec, tree, rng);
      if (level != null) {
        return level;
      }
    }

    if (bestFallback != null) {
      final level = _assembleLevel(spec, bestFallback, rng);
      if (level != null) {
        return level;
      }
    }

    throw StateError('Failed to generate solvable level for level #${spec.id}.');
  }

  static double _branchRateFor(int flowerCount, int attempt) {
    final base = switch (flowerCount) {
      1 => 0.12,
      2 => 0.25,
      3 => 0.35,
      _ => 0.45,
    };
    return (base + (attempt ~/ 8) * 0.08).clamp(0.1, 0.85);
  }

  static Level? _assembleLevel(
    LevelSpec spec,
    SolutionTree tree,
    DeterministicRng rng,
  ) {
    final types = List.generate(
      spec.height,
      (_) => List.filled(spec.width, PipeType.empty),
    );
    final solutionRots = List.generate(
      spec.height,
      (_) => List.filled(spec.width, 0),
    );
    final locked = List.generate(
      spec.height,
      (_) => List.filled(spec.width, false),
    );

    // 1. Place solved tree pipes; source and flower tiles are always locked.
    for (final pos in tree.kept) {
      final (type, rot) = _matchPipeForDirections(
        pos: pos,
        dirs: tree.edges[pos]!,
        sourcePos: tree.sourcePos,
        flowers: tree.flowers,
      );
      types[pos.row][pos.col] = type;
      solutionRots[pos.row][pos.col] = rot;
      if (type == PipeType.source || type == PipeType.flower) {
        locked[pos.row][pos.col] = true;
      }
    }

    // 2. Lock optional intermediate guide pipes while leaving >= 3 rotatable.
    final lockCandidates = [
      for (final pos in tree.kept)
        if (!locked[pos.row][pos.col] &&
            types[pos.row][pos.col] != PipeType.cross)
          pos,
    ];
    rng.shuffle(lockCandidates);
    final maxLockable = (lockCandidates.length - 3).clamp(
      0,
      lockCandidates.length,
    );
    final toLock = spec.lockedPipeCount.clamp(0, maxLockable);
    for (var i = 0; i < toLock; i++) {
      final pos = lockCandidates[i];
      locked[pos.row][pos.col] = true;
    }

    // 3. Populate remaining cells with decoy pipes or empty garden tiles.
    for (var r = 0; r < spec.height; r++) {
      for (var c = 0; c < spec.width; c++) {
        if (tree.kept.contains(GridPos(r, c))) {
          continue;
        }
        if (rng.nextBool(spec.decoyDensity)) {
          types[r][c] = _pickDecoyType(rng);
          solutionRots[r][c] = rng.nextInt(4);
        }
      }
    }

    // 4. Scramble rotatable solution pipes away from their solution openings.
    final startRots = [for (final row in solutionRots) List<int>.of(row)];
    final rotatable = [
      for (final pos in tree.kept)
        if (!locked[pos.row][pos.col] &&
            types[pos.row][pos.col] != PipeType.cross)
          pos,
    ];
    if (rotatable.length < 2) {
      return null;
    }

    rng.shuffle(rotatable);
    final scrambleCount = (rotatable.length * 0.85).ceil().clamp(
      2,
      rotatable.length,
    );
    for (var i = 0; i < scrambleCount; i++) {
      final pos = rotatable[i];
      startRots[pos.row][pos.col] = _scrambleRotation(
        types[pos.row][pos.col],
        solutionRots[pos.row][pos.col],
        rng,
      );
    }

    // 5. Ensure the starting board is never already solved.
    var startTiles = _buildGrid(spec.height, spec.width, types, startRots, locked);
    if (FlowCalculator.isWon(Board(startTiles))) {
      for (var i = scrambleCount; i < rotatable.length; i++) {
        final pos = rotatable[i];
        startRots[pos.row][pos.col] = _scrambleRotation(
          types[pos.row][pos.col],
          solutionRots[pos.row][pos.col],
          rng,
        );
      }
      startTiles = _buildGrid(spec.height, spec.width, types, startRots, locked);
      if (FlowCalculator.isWon(Board(startTiles))) {
        return null;
      }
    }

    // 6. Sum minimum clockwise rotations needed across solution tiles.
    var parMoves = 0;
    for (final pos in tree.kept) {
      if (locked[pos.row][pos.col]) {
        continue;
      }
      parMoves += minClockwiseRotationsToMatch(
        types[pos.row][pos.col],
        startRots[pos.row][pos.col],
        solutionRots[pos.row][pos.col],
      );
    }
    if (parMoves <= 0) {
      return null;
    }

    final level = Level(
      id: spec.id,
      width: spec.width,
      height: spec.height,
      tiles: startTiles,
      parMoves: parMoves,
      worldName: spec.worldName,
      solutionRotations: solutionRots,
      solutionPositions: tree.kept,
      seed: spec.seed,
    );

    return FlowCalculator.isWon(level.toSolutionBoard()) ? level : null;
  }

  static (PipeType, int) _matchPipeForDirections({
    required GridPos pos,
    required Set<Direction> dirs,
    required GridPos sourcePos,
    required Set<GridPos> flowers,
  }) {
    if (pos == sourcePos) {
      return (PipeType.source, dirs.single.index);
    }
    if (flowers.contains(pos)) {
      return (PipeType.flower, dirs.single.index);
    }
    const candidates = [
      PipeType.straight,
      PipeType.elbow,
      PipeType.tee,
      PipeType.cross,
    ];
    for (final type in candidates) {
      for (var rot = 0; rot < 4; rot++) {
        final open = openDirectionsFor(type, rot);
        if (open.length == dirs.length && open.containsAll(dirs)) {
          return (type, rot);
        }
      }
    }
    throw StateError('No pipe matches directions $dirs at $pos.');
  }

  static PipeType _pickDecoyType(DeterministicRng rng) {
    final roll = rng.nextInt(100);
    if (roll < 45) {
      return PipeType.elbow;
    }
    if (roll < 80) {
      return PipeType.straight;
    }
    return PipeType.tee;
  }

  static int _scrambleRotation(
    PipeType type,
    int solutionRotation,
    DeterministicRng rng,
  ) {
    if (type == PipeType.straight) {
      return normalizeRotation(solutionRotation + (rng.nextBool() ? 1 : 3));
    }
    return normalizeRotation(solutionRotation + 1 + rng.nextInt(3));
  }

  static List<List<Tile>> _buildGrid(
    int height,
    int width,
    List<List<PipeType>> types,
    List<List<int>> rotations,
    List<List<bool>> locked,
  ) {
    return [
      for (var r = 0; r < height; r++)
        [
          for (var c = 0; c < width; c++)
            Tile(
              type: types[r][c],
              row: r,
              col: c,
              rotation: rotations[r][c],
              isLocked: locked[r][c],
            ),
        ],
    ];
  }
}
