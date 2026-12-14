/// Functional pipe shape of a tile on the Pipe Bloom board.
enum PipeType {
  /// Empty garden cell with no pipe openings.
  empty,

  /// Straight pipe connecting two opposite sides (base: up and down).
  straight,

  /// 90-degree corner pipe connecting two adjacent sides (base: up and right).
  elbow,

  /// T-junction pipe connecting three sides (base: up, right, and down).
  tee,

  /// Four-way cross pipe connecting all four sides.
  cross,

  /// Water source spout with a single outlet (base: up).
  source,

  /// Flower bud with a single water inlet (base: up).
  flower,
}
