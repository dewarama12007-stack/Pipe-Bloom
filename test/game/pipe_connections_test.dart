import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/game/game.dart';

void main() {
  group('Direction helpers', () {
    test('opposite returns the matching facing cardinal side', () {
      expect(Direction.up.opposite, Direction.down);
      expect(Direction.right.opposite, Direction.left);
      expect(Direction.down.opposite, Direction.up);
      expect(Direction.left.opposite, Direction.right);
    });

    test('rotateClockwise wraps cleanly across positive and negative steps', () {
      expect(Direction.up.rotateClockwise(), Direction.right);
      expect(Direction.up.rotateClockwise(2), Direction.down);
      expect(Direction.up.rotateClockwise(3), Direction.left);
      expect(Direction.up.rotateClockwise(4), Direction.up);
      expect(Direction.up.rotateClockwise(-1), Direction.left);
    });
  });

  group('openDirectionsFor every PipeType and rotation (0..3)', () {
    test('empty has no openings for any rotation', () {
      for (var rot = 0; rot < 4; rot++) {
        expect(openDirectionsFor(PipeType.empty, rot), isEmpty);
      }
    });

    test('straight alternates vertical and horizontal across rotations', () {
      expect(
        openDirectionsFor(PipeType.straight, 0),
        {Direction.up, Direction.down},
      );
      expect(
        openDirectionsFor(PipeType.straight, 1),
        {Direction.right, Direction.left},
      );
      expect(
        openDirectionsFor(PipeType.straight, 2),
        {Direction.up, Direction.down},
      );
      expect(
        openDirectionsFor(PipeType.straight, 3),
        {Direction.right, Direction.left},
      );
    });

    test('elbow rotates clockwise through all four corners', () {
      expect(
        openDirectionsFor(PipeType.elbow, 0),
        {Direction.up, Direction.right},
      );
      expect(
        openDirectionsFor(PipeType.elbow, 1),
        {Direction.right, Direction.down},
      );
      expect(
        openDirectionsFor(PipeType.elbow, 2),
        {Direction.down, Direction.left},
      );
      expect(
        openDirectionsFor(PipeType.elbow, 3),
        {Direction.left, Direction.up},
      );
    });

    test('tee rotates clockwise through all four T orientations', () {
      expect(
        openDirectionsFor(PipeType.tee, 0),
        {Direction.up, Direction.right, Direction.down},
      );
      expect(
        openDirectionsFor(PipeType.tee, 1),
        {Direction.right, Direction.down, Direction.left},
      );
      expect(
        openDirectionsFor(PipeType.tee, 2),
        {Direction.down, Direction.left, Direction.up},
      );
      expect(
        openDirectionsFor(PipeType.tee, 3),
        {Direction.left, Direction.up, Direction.right},
      );
    });

    test('cross opens all four sides for every rotation', () {
      const allSides = {
        Direction.up,
        Direction.right,
        Direction.down,
        Direction.left,
      };
      for (var rot = 0; rot < 4; rot++) {
        expect(openDirectionsFor(PipeType.cross, rot), allSides);
      }
    });

    test('source opens one side rotating clockwise from up', () {
      expect(openDirectionsFor(PipeType.source, 0), {Direction.up});
      expect(openDirectionsFor(PipeType.source, 1), {Direction.right});
      expect(openDirectionsFor(PipeType.source, 2), {Direction.down});
      expect(openDirectionsFor(PipeType.source, 3), {Direction.left});
    });

    test('flower opens one side rotating clockwise from up', () {
      expect(openDirectionsFor(PipeType.flower, 0), {Direction.up});
      expect(openDirectionsFor(PipeType.flower, 1), {Direction.right});
      expect(openDirectionsFor(PipeType.flower, 2), {Direction.down});
      expect(openDirectionsFor(PipeType.flower, 3), {Direction.left});
    });

    test('normalizeRotation wraps negative and overflow quarter-turns', () {
      expect(normalizeRotation(-1), 3);
      expect(normalizeRotation(-4), 0);
      expect(normalizeRotation(4), 0);
      expect(normalizeRotation(7), 3);
      expect(
        openDirectionsFor(PipeType.elbow, 5),
        openDirectionsFor(PipeType.elbow, 1),
      );
    });
  });

  group('Tile rotation rules', () {
    test('rotatedClockwise increments rotation and wraps 3 to 0', () {
      var tile = const Tile(type: PipeType.elbow, row: 0, col: 0);
      tile = tile.rotatedClockwise();
      expect(tile.rotation, 1);
      tile = tile.rotatedClockwise();
      expect(tile.rotation, 2);
      tile = tile.rotatedClockwise();
      expect(tile.rotation, 3);
      tile = tile.rotatedClockwise();
      expect(tile.rotation, 0);
    });

    test('locked and empty tiles cannot rotate', () {
      const locked = Tile(
        type: PipeType.straight,
        row: 0,
        col: 0,
        rotation: 1,
        isLocked: true,
      );
      const empty = Tile(type: PipeType.empty, row: 0, col: 1);

      expect(locked.canRotate, isFalse);
      expect(identical(locked.rotatedClockwise(), locked), isTrue);

      expect(empty.canRotate, isFalse);
      expect(identical(empty.rotatedClockwise(), empty), isTrue);
    });
  });
}
