import 'package:pipe_bloom/game/engine/flow_calculator.dart';
import 'package:pipe_bloom/game/engine/game_state.dart';
import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/move_record.dart';

/// Stateless pure Dart game engine managing Pipe Bloom state transitions.
abstract final class GameEngine {
  /// Starts a fresh puzzle session from [board] with target [parMoves],
  /// computing initial water flow immediately.
  static GameState start({
    required Board board,
    required int parMoves,
  }) {
    if (parMoves < 0) {
      throw ArgumentError.value(
        parMoves,
        'parMoves',
        'Par moves cannot be negative.',
      );
    }

    return GameState(
      initialBoard: board,
      board: board,
      parMoves: parMoves,
      moves: 0,
      flow: FlowCalculator.calculate(board),
    );
  }

  /// Rotates the tile at ([row], [col]) 90 degrees clockwise, increments the
  /// move counter, pushes a [MoveRecord] onto the undo stack, and recalculates
  /// water flow.
  ///
  /// Returns [state] unchanged if the target tile is locked or empty.
  static GameState rotateTile(GameState state, int row, int col) {
    final target = state.board.tileAt(row, col);
    if (!target.canRotate) {
      return state;
    }

    final nextBoard = state.board.rotateTile(row, col);
    final updatedTile = nextBoard.tileAt(row, col);
    final record = MoveRecord(
      row: row,
      col: col,
      previousRotation: target.rotation,
      newRotation: updatedTile.rotation,
      previousMoves: state.moves,
    );

    return GameState(
      initialBoard: state.initialBoard,
      board: nextBoard,
      parMoves: state.parMoves,
      moves: state.moves + 1,
      flow: FlowCalculator.calculate(nextBoard),
      undoStack: [...state.undoStack, record],
    );
  }

  /// Undoes the most recent move, restoring both the rotated tile's prior
  /// orientation and the previous move count, then recalculates water flow.
  ///
  /// Returns [state] unchanged if the undo stack is empty.
  static GameState undo(GameState state) {
    if (!state.canUndo) {
      return state;
    }

    final lastRecord = state.undoStack.last;
    final restoredBoard = state.board.withTileRotation(
      lastRecord.row,
      lastRecord.col,
      lastRecord.previousRotation,
    );
    final remainingUndo = state.undoStack.sublist(
      0,
      state.undoStack.length - 1,
    );

    return GameState(
      initialBoard: state.initialBoard,
      board: restoredBoard,
      parMoves: state.parMoves,
      moves: lastRecord.previousMoves,
      flow: FlowCalculator.calculate(restoredBoard),
      undoStack: remainingUndo,
    );
  }

  /// Resets the session back to [GameState.initialBoard] with zero moves and an
  /// empty undo stack.
  static GameState reset(GameState state) {
    return GameState(
      initialBoard: state.initialBoard,
      board: state.initialBoard,
      parMoves: state.parMoves,
      moves: 0,
      flow: FlowCalculator.calculate(state.initialBoard),
    );
  }
}
