import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/game/game.dart';

void main() {
  group('LevelCatalog structure and world progression', () {
    test('provides 30 levels across 3 worlds (10 each) with expected sizes', () {
      expect(LevelCatalog.allLevels.length, 30);

      final spring = LevelCatalog.forWorld(WorldNames.springMeadow);
      final lotus = LevelCatalog.forWorld(WorldNames.lotusPond);
      final sakura = LevelCatalog.forWorld(WorldNames.sakuraHill);

      expect(spring.length, 10);
      expect(lotus.length, 10);
      expect(sakura.length, 10);

      for (final level in spring) {
        expect(level.width, inInclusiveRange(4, 5));
        expect(level.height, inInclusiveRange(4, 5));
        expect(level.worldIndex, 0);
      }
      for (final level in lotus) {
        expect(level.width, inInclusiveRange(5, 6));
        expect(level.height, inInclusiveRange(5, 6));
        expect(level.worldIndex, 1);
      }
      for (final level in sakura) {
        expect(level.width, inInclusiveRange(6, 7));
        expect(level.height, inInclusiveRange(6, 7));
        expect(level.worldIndex, 2);
      }
    });

    test('gradually increases flowers, locked pipes, and decoys across worlds', () {
      double avgFlowers(List<Level> levels) =>
          levels.map((l) => l.toBoard().flowers.length).reduce((a, b) => a + b) /
          levels.length;

      double avgLockedPipes(List<Level> levels) =>
          levels
              .map(
                (l) => l
                    .toBoard()
                    .allTiles
                    .where(
                      (t) =>
                          t.isLocked &&
                          t.type != PipeType.source &&
                          t.type != PipeType.flower,
                    )
                    .length,
              )
              .reduce((a, b) => a + b) /
          levels.length;

      double avgDecoys(List<Level> levels) =>
          levels
              .map(
                (l) => l
                    .toBoard()
                    .allTiles
                    .where(
                      (t) =>
                          t.type != PipeType.empty &&
                          !l.solutionPositions.contains(t.pos),
                    )
                    .length,
              )
              .reduce((a, b) => a + b) /
          levels.length;

      final spring = LevelCatalog.forWorld(WorldNames.springMeadow);
      final lotus = LevelCatalog.forWorld(WorldNames.lotusPond);
      final sakura = LevelCatalog.forWorld(WorldNames.sakuraHill);

      expect(avgFlowers(lotus), greaterThan(avgFlowers(spring)));
      expect(avgFlowers(sakura), greaterThan(avgFlowers(lotus)));

      expect(avgLockedPipes(lotus), greaterThan(avgLockedPipes(spring)));
      expect(avgLockedPipes(sakura), greaterThan(avgLockedPipes(lotus)));

      expect(avgDecoys(lotus), greaterThan(avgDecoys(spring)));
      expect(avgDecoys(sakura), greaterThan(avgDecoys(lotus)));
    });

    test('byId validates bounds and returns matching level id', () {
      expect(() => LevelCatalog.byId(0), throwsRangeError);
      expect(() => LevelCatalog.byId(31), throwsRangeError);

      for (var id = 1; id <= 30; id++) {
        expect(LevelCatalog.byId(id).id, id);
      }
    });
  });

  group('Determinism', () {
    test('DeterministicRng produces identical streams for identical seeds', () {
      final a = DeterministicRng(424242);
      final b = DeterministicRng(424242);
      final c = DeterministicRng(999999);

      final seqA = [for (var i = 0; i < 20; i++) a.nextUint32()];
      final seqB = [for (var i = 0; i < 20; i++) b.nextUint32()];
      final seqC = [for (var i = 0; i < 20; i++) c.nextUint32()];

      expect(seqA, equals(seqB));
      expect(seqA, isNot(equals(seqC)));
    });

    test('re-generating all 30 specs yields identical boards and parMoves', () {
      for (final spec in LevelCatalog.specs) {
        final cached = LevelCatalog.byId(spec.id);
        final regenerated = LevelGenerator.generate(spec);

        expect(regenerated.toBoard(), equals(cached.toBoard()));
        expect(regenerated.toSolutionBoard(), equals(cached.toSolutionBoard()));
        expect(regenerated.parMoves, equals(cached.parMoves));
      }
    });
  });

  group('All 30 levels solvability, initial state, and parMoves', () {
    test('every level starts unsolved, is solvable, and matches parMoves', () {
      for (final level in LevelCatalog.allLevels) {
        final startBoard = level.toBoard();
        final solutionBoard = level.toSolutionBoard();

        // Must have exactly 1 source and expected flowers.
        expect(
          startBoard.sources.length,
          1,
          reason: 'Level ${level.id} should have one water source.',
        );
        expect(
          startBoard.flowers.length,
          LevelCatalog.specs[level.id - 1].flowerCount,
          reason: 'Level ${level.id} flower count mismatch.',
        );

        // Must NOT start already solved.
        expect(
          FlowCalculator.isWon(startBoard),
          isFalse,
          reason: 'Level ${level.id} must not start solved.',
        );

        // Solution board MUST be solved.
        expect(
          FlowCalculator.isWon(solutionBoard),
          isTrue,
          reason: 'Level ${level.id} solution board must bloom all flowers.',
        );

        // Par moves must be positive and match rotating solution tiles via engine.
        expect(
          level.parMoves,
          greaterThan(0),
          reason: 'Level ${level.id} parMoves must be positive.',
        );

        var state = GameEngine.start(board: startBoard, parMoves: level.parMoves);
        for (final pos in level.solutionPositions) {
          final tile = state.board.tileAt(pos.row, pos.col);
          final targetRot = level.solutionRotations[pos.row][pos.col];
          if (tile.isLocked) {
            expect(
              tile.rotation,
              targetRot,
              reason: 'Locked tile at $pos in level ${level.id} must match solution.',
            );
            continue;
          }
          final turns = minClockwiseRotationsToMatch(
            tile.type,
            tile.rotation,
            targetRot,
          );
          for (var t = 0; t < turns; t++) {
            state = GameEngine.rotateTile(state, pos.row, pos.col);
          }
        }

        expect(
          state.moves,
          level.parMoves,
          reason: 'Level ${level.id} solution turns should equal parMoves.',
        );
        expect(
          state.isWon,
          isTrue,
          reason: 'Level ${level.id} must be won after parMoves solution turns.',
        );
        expect(state.earnedStars, 3);
      }
    });
  });

  group('Hint system and preview formatter', () {
    test('findHint returns null on a solved board', () {
      final level = LevelCatalog.byId(1);
      expect(findHint(level, level.toSolutionBoard()), isNull);
    });

    test('following findHint solves all 30 levels within parMoves', () {
      for (final level in LevelCatalog.allLevels) {
        var state = GameEngine.start(
          board: level.toBoard(),
          parMoves: level.parMoves,
        );

        var guard = 0;
        while (!state.isWon) {
          final hint = findHint(level, state.board);
          expect(
            hint,
            isNotNull,
            reason: 'Unsolved level ${level.id} must always provide a hint.',
          );
          expect(hint!.rotationsNeeded, inInclusiveRange(1, 3));

          for (var t = 0; t < hint.rotationsNeeded; t++) {
            state = GameEngine.rotateTile(state, hint.pos.row, hint.pos.col);
          }

          guard++;
          expect(
            guard,
            lessThanOrEqualTo(level.width * level.height),
            reason: 'Hint loop exceeded grid size on level ${level.id}.',
          );
        }

        expect(state.isWon, isTrue);
        expect(state.moves, lessThanOrEqualTo(level.parMoves));
      }
    });

    test('formatLevelPreview renders level header, start, and solution grids', () {
      final preview = formatLevelPreview(LevelCatalog.byId(1));
      expect(preview, contains('Level 1: Spring Meadow'));
      expect(preview, contains('Start (scrambled):'));
      expect(preview, contains('Solution:'));
    });
  });
}
