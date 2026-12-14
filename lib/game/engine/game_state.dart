import 'package:pipe_bloom/game/engine/star_rating.dart';
import 'package:pipe_bloom/game/models/board.dart';
import 'package:pipe_bloom/game/models/flow_result.dart';
import 'package:pipe_bloom/game/models/move_record.dart';

/// Immutable snapshot of an active Pipe Bloom puzzle session.
class GameState {
  /// Creates a [GameState] with an unmodifiable [undoStack].
  GameState({
    required this.initialBoard,
    required this.board,
    required this.parMoves,
    required this.moves,
    required this.flow,
    List<MoveRecord> undoStack = const [],
  }) : undoStack = List<MoveRecord>.unmodifiable(undoStack);

  /// Original board layout at the start of the level (used for reset).
  final Board initialBoard;

  /// Current board configuration after player moves.
  final Board board;

  /// Target move count required to earn 3 stars.
  final int parMoves;

  /// Total valid rotation moves made so far.
  final int moves;

  /// Current water-flow and bloomed-flower evaluation.
  final FlowResult flow;

  /// Unlimited LIFO history of player moves for undo support.
  final List<MoveRecord> undoStack;

  /// Returns `true` when all flowers on the board have bloomed.
  bool get isWon => flow.isWon;

  /// Returns `true` when at least one move can be undone.
  bool get canUndo => undoStack.isNotEmpty;

  /// Number of moves currently stored in the undo stack.
  int get undoDepth => undoStack.length;

  /// Projected star rating (1–3) for the current [moves] vs [parMoves].
  int get starRating => calculateStarRating(moves: moves, parMoves: parMoves);

  /// Earned star rating once [isWon] is `true`, or `null` while still playing.
  int? get earnedStars => isWon ? starRating : null;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GameState &&
            other.initialBoard == initialBoard &&
            other.board == board &&
            other.parMoves == parMoves &&
            other.moves == moves &&
            other.flow == flow &&
            _listEquals(other.undoStack, undoStack);
  }

  @override
  int get hashCode => Object.hash(
    initialBoard,
    board,
    parMoves,
    moves,
    flow,
    Object.hashAll(undoStack),
  );

  @override
  String toString() {
    return 'GameState(moves: $moves/$parMoves, isWon: $isWon, '
        'undoDepth: $undoDepth)';
  }
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
