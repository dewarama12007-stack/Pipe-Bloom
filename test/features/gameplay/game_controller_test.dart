import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/features/gameplay/controller/game_controller.dart';

void main() {
  group('GameController', () {
    test('loads level, tracks moves, cumulative turns, and undo cleanly', () {
      final controller = GameController();
      addTearDown(controller.dispose);

      expect(controller.level.id, 1);
      expect(controller.moves, 0);
      expect(controller.canUndo, isFalse);
      expect(controller.isWon, isFalse);

      // Pick a rotatable tile on Level 1.
      final target = controller.board.allTiles.firstWhere((t) => t.canRotate);
      final initialRot = target.rotation;

      // Rotate 4 full times -> visualTurns climbs monotonically (no 270° rewind).
      for (var step = 1; step <= 4; step++) {
        controller.rotateTile(target.row, target.col);
        expect(controller.moves, step);
        expect(
          controller.tileListenable(target.row, target.col).value.visualTurns,
          initialRot + step,
        );
      }

      // Undo decrements visualTurns and restores moves.
      controller.undo();
      expect(controller.moves, 3);
      expect(
        controller.tileListenable(target.row, target.col).value.visualTurns,
        initialRot + 3,
      );
    });

    test('tapping a locked tile updates ONLY that tile shake tick', () {
      final controller = GameController(initialLevelId: 5);
      addTearDown(controller.dispose);

      final lockedTile = controller.board.allTiles.firstWhere(
        (t) => t.isLocked,
      );

      var controllerNotified = false;
      var lockedNotified = 0;
      var otherNotified = 0;

      final otherTile = controller.board.allTiles.firstWhere(
        (t) => t.pos != lockedTile.pos,
      );

      controller.addListener(() => controllerNotified = true);
      controller
          .tileListenable(lockedTile.row, lockedTile.col)
          .addListener(() => lockedNotified++);
      controller
          .tileListenable(otherTile.row, otherTile.col)
          .addListener(() => otherNotified++);

      controller.rotateTile(lockedTile.row, lockedTile.col);

      expect(controller.moves, 0);
      expect(controllerNotified, isFalse);
      expect(lockedNotified, 1);
      expect(otherNotified, 0);
      expect(
        controller
            .tileListenable(lockedTile.row, lockedTile.col)
            .value
            .lockedTapTick,
        1,
      );
    });

    test('requestHint highlights one tile and clears on next rotation', () {
      final controller = GameController();
      addTearDown(controller.dispose);

      final hint = controller.requestHint();
      expect(hint, isNotNull);
      expect(
        controller.tileListenable(hint!.pos.row, hint.pos.col).value.isHinted,
        isTrue,
      );

      controller.rotateTile(hint.pos.row, hint.pos.col);
      expect(controller.activeHint, isNull);
      expect(
        controller.tileListenable(hint.pos.row, hint.pos.col).value.isHinted,
        isFalse,
      );
    });

    test('solving a level increments winEventCount, awards stars, and restarts cleanly', () {
      final controller = GameController();
      addTearDown(controller.dispose);

      while (!controller.isWon) {
        final hint = controller.requestHint()!;
        for (var i = 0; i < hint.rotationsNeeded; i++) {
          controller.rotateTile(hint.pos.row, hint.pos.col);
        }
      }

      expect(controller.isWon, isTrue);
      expect(controller.winEventCount, 1);
      expect(controller.earnedStars, 3);

      // Extra taps after win are ignored.
      final movesAtWin = controller.moves;
      final rotatable = controller.board.allTiles.firstWhere(
        (t) => t.canRotate,
      );
      controller.rotateTile(rotatable.row, rotatable.col);
      expect(controller.moves, movesAtWin);

      // Restart clears win and moves.
      controller.restart();
      expect(controller.isWon, isFalse);
      expect(controller.moves, 0);
      expect(controller.canUndo, isFalse);
    });

    test('restart snaps visualTurns via shortest angle and clamps invalid level IDs', () {
      final controller = GameController(initialLevelId: 999);
      addTearDown(controller.dispose);
      expect(controller.level.id, 30);

      final target = controller.board.allTiles.firstWhere((t) => t.canRotate);
      final startRot = target.rotation;

      // Spin 9 times (+9 quarter-turns = 2.25 revolutions -> +1 mod 4).
      for (var i = 0; i < 9; i++) {
        controller.rotateTile(target.row, target.col);
      }
      final beforeRestart = controller
          .tileListenable(target.row, target.col)
          .value
          .visualTurns;
      expect(beforeRestart, startRot + 9);

      // Restart should unwind by only -1 quarter-turn (not -9 helicopter spins).
      controller.restart();
      final afterRestart = controller
          .tileListenable(target.row, target.col)
          .value
          .visualTurns;
      expect((afterRestart - beforeRestart).abs(), lessThanOrEqualTo(2));
      expect(afterRestart % 4, startRot % 4);
    });
  });
}
