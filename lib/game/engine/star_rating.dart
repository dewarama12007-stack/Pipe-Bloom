/// Calculates the 1–3 star rating for a completed level from [moves] and
/// [parMoves].
///
/// Rules:
/// - **3 stars** if `moves <= parMoves`
/// - **2 stars** if `moves <= parMoves * 1.5`
/// - **1 star** otherwise
///
/// Uses exact integer arithmetic (`moves * 2 <= parMoves * 3`) to avoid
/// floating-point precision drift.
int calculateStarRating({
  required int moves,
  required int parMoves,
}) {
  if (moves < 0) {
    throw ArgumentError.value(moves, 'moves', 'Moves cannot be negative.');
  }
  if (parMoves < 0) {
    throw ArgumentError.value(
      parMoves,
      'parMoves',
      'Par moves cannot be negative.',
    );
  }

  if (moves <= parMoves) {
    return 3;
  }
  if (moves * 2 <= parMoves * 3) {
    return 2;
  }
  return 1;
}
