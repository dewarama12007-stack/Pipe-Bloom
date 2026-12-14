import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/game/game.dart';

Board _sampleBoard() {
  return Board(const [
    [
      Tile(type: PipeType.source, row: 0, col: 0, rotation: 1, isLocked: true),
      Tile(type: PipeType.straight, row: 0, col: 1),
      Tile(type: PipeType.flower, row: 0, col: 2, rotation: 3, isLocked: true),
    ],
    [
      Tile(type: PipeType.empty, row: 1, col: 0),
      Tile(type: PipeType.elbow, row: 1, col: 1, rotation: 2),
      Tile(type: PipeType.tee, row: 1, col: 2, rotation: 3),
    ],
  ]);
}

void main() {
  group('Board validation and accessors', () {
    test('rejects empty grid, jagged rows, and mismatched tile coordinates', () {
      expect(() => Board(const []), throwsArgumentError);
      expect(() => Board(const [[]]), throwsArgumentError);
      expect(
        () => Board(const [
          [Tile(type: PipeType.empty, row: 0, col: 0)],
          [
            Tile(type: PipeType.empty, row: 1, col: 0),
            Tile(type: PipeType.empty, row: 1, col: 1),
          ],
        ]),
        throwsArgumentError,
      );
      expect(
        () => Board(const [
          [Tile(type: PipeType.empty, row: 2, col: 0)],
        ]),
        throwsArgumentError,
      );
    });

    test('tileAt throws out of bounds while maybeTileAt returns null', () {
      final board = _sampleBoard();
      expect(board.rows, 2);
      expect(board.cols, 3);
      expect(board.tileCount, 6);

      expect(() => board.tileAt(-1, 0), throwsRangeError);
      expect(() => board.tileAt(2, 0), throwsRangeError);
      expect(() => board.tileAt(0, 3), throwsRangeError);

      expect(board.maybeTileAt(const GridPos(-1, 0)), isNull);
      expect(board.maybeTileAt(const GridPos(0, 1))?.type, PipeType.straight);
    });

    test('sources and flowers list matching tiles', () {
      final board = _sampleBoard();
      expect(board.sources.map((tile) => tile.pos), [const GridPos(0, 0)]);
      expect(board.flowers.map((tile) => tile.pos), [const GridPos(0, 2)]);
    });
  });

  group('Board immutable updates', () {
    test('rotateTile returns new Board without mutating the original', () {
      final original = _sampleBoard();
      final rotated = original.rotateTile(0, 1);

      expect(original.tileAt(0, 1).rotation, 0);
      expect(rotated.tileAt(0, 1).rotation, 1);
      expect(rotated, isNot(equals(original)));
      expect(rotated.tileAt(1, 1), original.tileAt(1, 1));
    });

    test('rotateTile leaves locked and empty tiles unchanged', () {
      final board = _sampleBoard();
      expect(identical(board.rotateTile(0, 0), board), isTrue);
      expect(identical(board.rotateTile(1, 0), board), isTrue);
    });

    test('withTileRotation restores exact rotation immutably', () {
      final board = _sampleBoard();
      final rotated = board.rotateTile(1, 1);
      expect(rotated.tileAt(1, 1).rotation, 3);

      final restored = rotated.withTileRotation(1, 1, 2);
      expect(restored, equals(board));
      expect(rotated.tileAt(1, 1).rotation, 3);
    });
  });
}
