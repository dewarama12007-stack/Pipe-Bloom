import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/game/game.dart';

/// 2x3 puzzle solvable in 2 moves:
/// - (0,1) straight starts vertical (rot 0), needs 1 rotation to horizontal (1)
/// - (0,2) elbow starts up+right (rot 0), needs 2 rotations to down+left (2)
/// Total optimal moves = 3.
Board _twoFlowerPuzzle() {
  return Board(const [
    [
      Tile(type: PipeType.source, row: 0, col: 0, rotation: 1, isLocked: true),
      Tile(type: PipeType.tee, row: 0, col: 1), // Needs rot 1 (R,D,L) -> 1 move
      Tile(type: PipeType.elbow, row: 0, col: 2), // Needs rot 2 (D,L) -> 2 moves
    ],
    [
      Tile(type: PipeType.empty, row: 1, col: 0),
      Tile(type: PipeType.flower, row: 1, col: 1, isLocked: true),
      Tile(type: PipeType.flower, row: 1, col: 2, isLocked: true),
    ],
  ]);
}

void main() {
  group('GameEngine gameplay, win detection, and undo', () {
    test('start initializes moves to 0, empty undo stack, and initial flow', () {
      final board = _twoFlowerPuzzle();
      final state = GameEngine.start(board: board, parMoves: 3);

      expect(state.moves, 0);
      expect(state.parMoves, 3);
      expect(state.canUndo, isFalse);
      expect(state.undoDepth, 0);
      expect(state.isWon, isFalse);
      expect(state.earnedStars, isNull);
      expect(state.flow.filledTiles, {const GridPos(0, 0)});
    });

    test('start rejects negative parMoves', () {
      expect(
        () => GameEngine.start(board: _twoFlowerPuzzle(), parMoves: -1),
        throwsArgumentError,
      );
    });

    test('rotateTile on locked or empty tile does not increment moves or undo', () {
      final state = GameEngine.start(board: _twoFlowerPuzzle(), parMoves: 3);

      final afterLocked = GameEngine.rotateTile(state, 0, 0);
      expect(identical(afterLocked, state), isTrue);
      expect(afterLocked.moves, 0);
      expect(afterLocked.canUndo, isFalse);

      final afterEmpty = GameEngine.rotateTile(state, 1, 0);
      expect(identical(afterEmpty, state), isTrue);
      expect(afterEmpty.moves, 0);
      expect(afterEmpty.canUndo, isFalse);
    });

    test('solving puzzle blooms flowers progressively and detects win', () {
      var state = GameEngine.start(board: _twoFlowerPuzzle(), parMoves: 3);

      // Move 1: rotate tee (0,1) from 0 -> 1 (right, down, left) -> blooms (1,1).
      state = GameEngine.rotateTile(state, 0, 1);
      expect(state.moves, 1);
      expect(state.flow.bloomedFlowers, {const GridPos(1, 1)});
      expect(state.isWon, isFalse);

      // Move 2: rotate elbow (0,2) from 0 -> 1 (right, down) -> still disconnected.
      state = GameEngine.rotateTile(state, 0, 2);
      expect(state.moves, 2);
      expect(state.isWon, isFalse);

      // Move 3: rotate elbow (0,2) from 1 -> 2 (down, left) -> blooms (1,2) -> WIN!
      state = GameEngine.rotateTile(state, 0, 2);
      expect(state.moves, 3);
      expect(state.flow.bloomedFlowers, {
        const GridPos(1, 1),
        const GridPos(1, 2),
      });
      expect(state.isWon, isTrue);
      expect(state.earnedStars, 3);
    });

    test('undo restores previous rotation, move count, and flow state', () {
      var state = GameEngine.start(board: _twoFlowerPuzzle(), parMoves: 3);
      state = GameEngine.rotateTile(state, 0, 1);
      state = GameEngine.rotateTile(state, 0, 2);
      state = GameEngine.rotateTile(state, 0, 2);
      expect(state.isWon, isTrue);
      expect(state.moves, 3);

      // Undo winning move -> no longer won, moves restored to 2, elbow back to 1.
      state = GameEngine.undo(state);
      expect(state.isWon, isFalse);
      expect(state.earnedStars, isNull);
      expect(state.moves, 2);
      expect(state.board.tileAt(0, 2).rotation, 1);
      expect(state.flow.bloomedFlowers, {const GridPos(1, 1)});
    });

    test('unlimited undo unwinds many moves back to exact initial state', () {
      final initial = GameEngine.start(board: _twoFlowerPuzzle(), parMoves: 3);
      var state = initial;

      // Perform 12 moves across two tiles.
      for (var i = 0; i < 12; i++) {
        final col = i.isEven ? 1 : 2;
        state = GameEngine.rotateTile(state, 0, col);
      }

      expect(state.moves, 12);
      expect(state.undoDepth, 12);

      // Undo all 12 moves one by one.
      for (var expectedMoves = 11; expectedMoves >= 0; expectedMoves--) {
        state = GameEngine.undo(state);
        expect(state.moves, expectedMoves);
        expect(state.undoDepth, expectedMoves);
      }

      expect(state, equals(initial));
      expect(state.canUndo, isFalse);
    });

    test('undo on empty stack is a safe no-op', () {
      final initial = GameEngine.start(board: _twoFlowerPuzzle(), parMoves: 3);
      final afterUndo = GameEngine.undo(initial);
      expect(identical(afterUndo, initial), isTrue);
    });

    test('reset restores initialBoard, clears moves and undo stack', () {
      final initial = GameEngine.start(board: _twoFlowerPuzzle(), parMoves: 3);
      var state = GameEngine.rotateTile(initial, 0, 1);
      state = GameEngine.rotateTile(state, 0, 2);

      final resetState = GameEngine.reset(state);
      expect(resetState, equals(initial));
      expect(resetState.moves, 0);
      expect(resetState.canUndo, isFalse);
    });
  });

  group('calculateStarRating', () {
    test('awards 3 stars when moves <= parMoves', () {
      expect(calculateStarRating(moves: 0, parMoves: 4), 3);
      expect(calculateStarRating(moves: 3, parMoves: 4), 3);
      expect(calculateStarRating(moves: 4, parMoves: 4), 3);
    });

    test('awards 2 stars when parMoves < moves <= parMoves * 1.5 (even par)', () {
      // par = 4 -> 1.5x threshold is 6.0
      expect(calculateStarRating(moves: 5, parMoves: 4), 2);
      expect(calculateStarRating(moves: 6, parMoves: 4), 2);
      expect(calculateStarRating(moves: 7, parMoves: 4), 1);
    });

    test('awards 2 stars using exact 1.5x threshold for odd parMoves', () {
      // par = 5 -> 1.5x threshold is 7.5 (7 -> 2 stars, 8 -> 1 star)
      expect(calculateStarRating(moves: 6, parMoves: 5), 2);
      expect(calculateStarRating(moves: 7, parMoves: 5), 2);
      expect(calculateStarRating(moves: 8, parMoves: 5), 1);
    });

    test('handles zero parMoves and rejects negative inputs', () {
      expect(calculateStarRating(moves: 0, parMoves: 0), 3);
      expect(calculateStarRating(moves: 1, parMoves: 0), 1);
      expect(
        () => calculateStarRating(moves: -1, parMoves: 3),
        throwsArgumentError,
      );
      expect(
        () => calculateStarRating(moves: 1, parMoves: -2),
        throwsArgumentError,
      );
    });
  });

  group('Architecture boundary', () {
    test('lib/game/ contains zero Flutter or dart:ui imports', () {
      final gameDir = Directory('lib/game');
      expect(gameDir.existsSync(), isTrue);

      final dartFiles = gameDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList();

      expect(dartFiles, isNotEmpty);
      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(
          content.contains('package:flutter'),
          isFalse,
          reason: '${file.path} must remain pure Dart without Flutter imports.',
        );
        expect(
          content.contains("import 'dart:ui'"),
          isFalse,
          reason: '${file.path} must remain pure Dart without dart:ui imports.',
        );
      }
    });
  });
}
