import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/game/game.dart';

Tile _t(PipeType type, int r, int c, [int rot = 0, bool locked = false]) {
  return Tile(type: type, row: r, col: c, rotation: rot, isLocked: locked);
}

void main() {
  group('FlowCalculator basic connectivity', () {
    test('source without flowers fills only itself and is not won', () {
      final board = Board([
        [_t(PipeType.source, 0, 0, 1, true), _t(PipeType.empty, 0, 1)],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {const GridPos(0, 0)});
      expect(result.bloomedFlowers, isEmpty);
      expect(result.totalFlowers, 0);
      expect(result.isWon, isFalse);
    });

    test('board with no source leaves all tiles dry', () {
      final board = Board([
        [_t(PipeType.straight, 0, 0, 1), _t(PipeType.flower, 0, 1, 3, true)],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, isEmpty);
      expect(result.bloomedFlowers, isEmpty);
      expect(result.isWon, isFalse);
    });

    test('one-sided opening does not pass water to adjacent tile', () {
      final board = Board([
        [
          _t(PipeType.source, 0, 0, 1, true), // opens right
          _t(PipeType.straight, 0, 1), // opens up/down only
          _t(PipeType.flower, 0, 2, 3, true),
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {const GridPos(0, 0)});
      expect(result.bloomedFlowers, isEmpty);
      expect(result.isWon, isFalse);
    });

    test('mutually connected straight path fills pipes and blooms flower', () {
      final board = Board([
        [
          _t(PipeType.source, 0, 0, 1, true),
          _t(PipeType.straight, 0, 1, 1),
          _t(PipeType.flower, 0, 2, 3, true),
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {
        const GridPos(0, 0),
        const GridPos(0, 1),
        const GridPos(0, 2),
      });
      expect(result.bloomedFlowers, {const GridPos(0, 2)});
      expect(result.isWon, isTrue);
    });

    test('flower facing away from incoming water does not bloom', () {
      final board = Board([
        [
          _t(PipeType.source, 0, 0, 1, true),
          _t(PipeType.straight, 0, 1, 1),
          _t(PipeType.flower, 0, 2, 0, true), // opens UP, not LEFT
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {const GridPos(0, 0), const GridPos(0, 1)});
      expect(result.bloomedFlowers, isEmpty);
      expect(result.isWon, isFalse);
    });
  });

  group('FlowCalculator complex topologies', () {
    test('disconnected connected-component island remains dry', () {
      final board = Board([
        [
          _t(PipeType.source, 0, 0, 1, true),
          _t(PipeType.empty, 0, 1),
          _t(PipeType.straight, 0, 2, 1),
          _t(PipeType.flower, 0, 3, 3, true),
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {const GridPos(0, 0)});
      expect(result.bloomedFlowers, isEmpty);
      expect(result.isWon, isFalse);
    });

    test('dead-end branch fills cleanly while valid branch blooms flower', () {
      // (0,0) Source(R) -> (0,1) Tee(R,D,L) -> (0,2) Straight(R,L) [dead end]
      //                         |
      //                    (1,1) Flower(U)
      final board = Board([
        [
          _t(PipeType.source, 0, 0, 1, true),
          _t(PipeType.tee, 0, 1, 1),
          _t(PipeType.straight, 0, 2, 1),
        ],
        [
          _t(PipeType.empty, 1, 0),
          _t(PipeType.flower, 1, 1, 0, true),
          _t(PipeType.empty, 1, 2),
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {
        const GridPos(0, 0),
        const GridPos(0, 1),
        const GridPos(0, 2),
        const GridPos(1, 1),
      });
      expect(result.bloomedFlowers, {const GridPos(1, 1)});
      expect(result.isWon, isTrue);
    });

    test('closed pipe loop terminates without cycling and feeds flower', () {
      // (0,0) Source(R) -> (0,1) Tee(R,D,L) -- (0,2) Elbow(D,L)
      //                        |                   |
      //                    (1,1) Elbow(U,R) -- (1,2) Tee(U,D,L)
      //                                            |
      //                                        (2,2) Flower(U)
      final board = Board([
        [
          _t(PipeType.source, 0, 0, 1, true),
          _t(PipeType.tee, 0, 1, 1),
          _t(PipeType.elbow, 0, 2, 2),
        ],
        [
          _t(PipeType.empty, 1, 0),
          _t(PipeType.elbow, 1, 1),
          _t(PipeType.tee, 1, 2, 2),
        ],
        [
          _t(PipeType.empty, 2, 0),
          _t(PipeType.empty, 2, 1),
          _t(PipeType.flower, 2, 2, 0, true),
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.filledTiles, {
        const GridPos(0, 0),
        const GridPos(0, 1),
        const GridPos(0, 2),
        const GridPos(1, 1),
        const GridPos(1, 2),
        const GridPos(2, 2),
      });
      expect(result.bloomedFlowers, {const GridPos(2, 2)});
      expect(result.isWon, isTrue);
    });

    test('cross junction distributes water to multiple flowers', () {
      final board = Board([
        [
          _t(PipeType.empty, 0, 0),
          _t(PipeType.flower, 0, 1, 2, true),
          _t(PipeType.empty, 0, 2),
        ],
        [
          _t(PipeType.source, 1, 0, 1, true),
          _t(PipeType.cross, 1, 1),
          _t(PipeType.flower, 1, 2, 3, true),
        ],
        [
          _t(PipeType.empty, 2, 0),
          _t(PipeType.flower, 2, 1, 0, true),
          _t(PipeType.empty, 2, 2),
        ],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.bloomedFlowers, {
        const GridPos(0, 1),
        const GridPos(1, 2),
        const GridPos(2, 1),
      });
      expect(result.totalFlowers, 3);
      expect(result.isWon, isTrue);
    });

    test('multiple flowers require ALL flowers to bloom for a win', () {
      final board = Board([
        [_t(PipeType.empty, 0, 0), _t(PipeType.flower, 0, 1, 2, true)],
        [
          _t(PipeType.source, 1, 0, 1, true),
          _t(PipeType.elbow, 1, 1, 3), // connects left & up only
        ],
        [_t(PipeType.empty, 2, 0), _t(PipeType.flower, 2, 1, 0, true)],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.bloomedFlowers, {const GridPos(0, 1)});
      expect(result.totalFlowers, 2);
      expect(result.isWon, isFalse);
      expect(result.isBloomed(const GridPos(0, 1)), isTrue);
      expect(result.isBloomed(const GridPos(2, 1)), isFalse);
    });

    test('multiple sources can independently bloom separate flowers', () {
      final board = Board([
        [_t(PipeType.source, 0, 0, 1, true), _t(PipeType.flower, 0, 1, 3, true)],
        [_t(PipeType.source, 1, 0, 1, true), _t(PipeType.flower, 1, 1, 3, true)],
      ]);

      final result = FlowCalculator.calculate(board);
      expect(result.bloomedFlowers, {const GridPos(0, 1), const GridPos(1, 1)});
      expect(result.isWon, isTrue);
    });
  });
}
