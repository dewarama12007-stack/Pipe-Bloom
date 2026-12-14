import 'package:flutter/foundation.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/gameplay/controller/tile_render_state.dart';
import 'package:pipe_bloom/game/game.dart';

export 'package:pipe_bloom/features/gameplay/controller/tile_render_state.dart'
    show TileRenderState, TileTapOutcome;

/// `ChangeNotifier` wrapping the pure Dart [GameEngine] for the gameplay UI.
///
/// Exposes granular per-tile [ValueListenable] instances via [tileListenable]
/// so tapping a tile or propagating water rebuilds only affected cells rather
/// than the entire grid.
class GameController extends ChangeNotifier {
  /// Creates a [GameController] and immediately loads [initialLevel] or
  /// `LevelCatalog.byId(initialLevelId)`.
  GameController({
    int initialLevelId = 1,
    Level? initialLevel,
  }) {
    final safeId = initialLevelId.clamp(1, LevelCatalog.totalLevels);
    final startLevel = initialLevel ?? LevelCatalog.byId(safeId);
    _initLevel(startLevel);
  }

  late Level _level;
  late GameState _state;
  LevelHint? _activeHint;
  int _winEventCount = 0;

  final Map<GridPos, ValueNotifier<TileRenderState>> _tileNotifiers = {};
  final Map<GridPos, int> _visualTurns = {};
  final Map<GridPos, int> _lockedTapTicks = {};

  /// Currently loaded puzzle level.
  Level get level => _level;

  /// Latest immutable engine snapshot.
  GameState get state => _state;

  /// Current board grid.
  Board get board => _state.board;

  /// Valid rotation moves performed in this attempt.
  int get moves => _state.moves;

  /// Target par moves for 3 stars.
  int get parMoves => _state.parMoves;

  /// Live star meter rating (1–3) for the current move count.
  int get currentStars => _state.starRating;

  /// Earned star rating once [isWon] is `true`, otherwise `null`.
  int? get earnedStars => _state.earnedStars;

  /// Whether all flowers on the board have bloomed.
  bool get isWon => _state.isWon;

  /// Whether at least one move can be undone.
  bool get canUndo => _state.canUndo;

  /// Whether another level exists after the current level.
  bool get hasNextLevel => _level.id < LevelCatalog.totalLevels;

  /// Number of flowers currently bloomed.
  int get bloomedCount => _state.flow.bloomedFlowers.length;

  /// Total flowers required to win the current level.
  int get totalFlowers => _state.flow.totalFlowers;

  /// Currently highlighted hint, or `null` when none is active.
  LevelHint? get activeHint => _activeHint;

  /// Monotonic counter incremented each time a level transitions into won state.
  int get winEventCount => _winEventCount;

  /// Returns a dedicated [ValueListenable] for the tile at ([row], [col]).
  ValueListenable<TileRenderState> tileListenable(int row, int col) =>
      _tileNotifiers[GridPos(row, col)] ??
      (throw RangeError('No tile notifier for ($row, $col).'));

  /// Loads a specific [Level], resetting moves, undo history, and tile state.
  void loadLevel(Level nextLevel) {
    _disposeTileNotifiers();
    _initLevel(nextLevel);
    notifyListeners();
  }

  /// Loads a level from [LevelCatalog] by its 1-based [levelId].
  void loadLevelById(int levelId) => loadLevel(LevelCatalog.byId(levelId));

  /// Advances to the next level in [LevelCatalog] if available.
  void loadNextLevel() {
    if (hasNextLevel) {
      loadLevelById(_level.id + 1);
    }
  }

  /// Taps the tile at ([row], [col]) and returns a [TileTapOutcome] for audio
  /// and haptic feedback.
  TileTapOutcome rotateTile(int row, int col) {
    if (isWon) {
      return TileTapOutcome.ignored;
    }

    final pos = GridPos(row, col);
    final tile = _state.board.tileAt(row, col);
    if (tile.isLocked) {
      final nextTick = (_lockedTapTicks[pos] ?? 0) + 1;
      _lockedTapTicks[pos] = nextTick;
      final notifier = _tileNotifiers[pos];
      if (notifier != null) {
        notifier.value = notifier.value.copyWith(lockedTapTick: nextTick);
      }
      return TileTapOutcome.locked;
    }
    if (!tile.canRotate) {
      return TileTapOutcome.ignored;
    }

    final prevFlow = _state.flow;
    final wasWon = _state.isWon;
    _activeHint = null;
    _visualTurns[pos] = (_visualTurns[pos] ?? tile.rotation) + 1;
    _state = GameEngine.rotateTile(_state, row, col);
    _syncTileNotifiers(previousFlow: prevFlow, animateWave: true);

    final outcome = _classifyTapOutcome(prevFlow: prevFlow, wasWon: wasWon);
    if (outcome == TileTapOutcome.levelWon) {
      _winEventCount++;
    }
    notifyListeners();
    return outcome;
  }

  TileTapOutcome _classifyTapOutcome({
    required FlowResult prevFlow,
    required bool wasWon,
  }) {
    if (!wasWon && _state.isWon) {
      return TileTapOutcome.levelWon;
    }
    if (_state.flow.bloomedFlowers
        .difference(prevFlow.bloomedFlowers)
        .isNotEmpty) {
      return TileTapOutcome.flowerBloomed;
    }
    if (_state.flow.filledTiles.difference(prevFlow.filledTiles).isNotEmpty) {
      return TileTapOutcome.waterConnected;
    }
    return TileTapOutcome.rotated;
  }

  /// Undoes the previous move, smoothly rotating the tile counter-clockwise
  /// and restoring prior moves and water flow.
  void undo() {
    if (!canUndo) {
      return;
    }

    final lastMove = _state.undoStack.last;
    final pos = GridPos(lastMove.row, lastMove.col);
    final prevFlow = _state.flow;

    _activeHint = null;
    _visualTurns[pos] = (_visualTurns[pos] ?? lastMove.newRotation) - 1;
    _state = GameEngine.undo(_state);

    _syncTileNotifiers(previousFlow: prevFlow, animateWave: false);
    notifyListeners();
  }

  /// Restarts the current level back to its initial scrambled layout.
  void restart() {
    final prevFlow = _state.flow;
    _activeHint = null;
    _state = GameEngine.reset(_state);

    for (final tile in _state.board.allTiles) {
      final pos = tile.pos;
      final current = _visualTurns[pos] ?? tile.rotation;
      // Snap to nearest congruent quarter-turn (-1, 0, +1, or +2) so tiles
      // never helicopter-spin multiple full revolutions on Restart/Replay.
      final modDiff = (tile.rotation - (current % 4) + 4) % 4;
      final shortestDelta = modDiff == 3 ? -1 : modDiff;
      _visualTurns[pos] = current + shortestDelta;
      _lockedTapTicks[pos] = 0;
    }

    _syncTileNotifiers(previousFlow: prevFlow, animateWave: false);
    notifyListeners();
  }

  /// Computes and highlights one misaligned solution tile to rotate next.
  LevelHint? requestHint() {
    if (isWon) {
      return null;
    }

    final prevHintPos = _activeHint?.pos;
    final nextHint = findHint(_level, _state.board);
    _activeHint = nextHint;

    if (prevHintPos != null && prevHintPos != nextHint?.pos) {
      _refreshSingleHint(prevHintPos, isHinted: false);
    }
    if (nextHint != null) {
      _refreshSingleHint(nextHint.pos, isHinted: true);
    }

    notifyListeners();
    return nextHint;
  }

  void _initLevel(Level targetLevel) {
    _level = targetLevel;
    _activeHint = null;
    _state = GameEngine.start(
      board: targetLevel.toBoard(),
      parMoves: targetLevel.parMoves,
    );
    _visualTurns.clear();
    _lockedTapTicks.clear();

    for (final tile in _state.board.allTiles) {
      final pos = tile.pos;
      _visualTurns[pos] = tile.rotation;
      _lockedTapTicks[pos] = 0;
      _tileNotifiers[pos] = ValueNotifier<TileRenderState>(
        TileRenderState(
          tile: tile,
          visualTurns: tile.rotation,
          isFilled: _state.flow.isFilled(pos),
          isBloomed: _state.flow.isBloomed(pos),
          flowDelayMs: 0,
          isHinted: false,
          lockedTapTick: 0,
        ),
      );
    }
  }

  void _syncTileNotifiers({
    required FlowResult previousFlow,
    required bool animateWave,
  }) {
    final nextFlow = _state.flow;
    final newlyFilled = animateWave
        ? nextFlow.filledTiles.difference(previousFlow.filledTiles)
        : const <GridPos>{};

    var minNewStep = 1 << 20;
    for (final pos in newlyFilled) {
      final dist = nextFlow.distanceAt(pos);
      if (dist >= 0 && dist < minNewStep) {
        minNewStep = dist;
      }
    }

    for (final tile in _state.board.allTiles) {
      final pos = tile.pos;
      final notifier = _tileNotifiers[pos];
      if (notifier == null) {
        continue;
      }

      final isNowFilled = nextFlow.isFilled(pos);
      final wasAlreadyFilled = notifier.value.isFilled;
      var delayMs = 0;
      if (newlyFilled.contains(pos)) {
        final relativeStep = (nextFlow.distanceAt(pos) - minNewStep).clamp(
          0,
          32,
        );
        delayMs = (relativeStep * AppSpacing.waterStaggerStepMs).clamp(
          0,
          AppSpacing.waterStaggerMaxMs,
        );
      } else if (isNowFilled && wasAlreadyFilled) {
        delayMs = notifier.value.flowDelayMs;
      }

      final nextState = TileRenderState(
        tile: tile,
        visualTurns: _visualTurns[pos] ?? tile.rotation,
        isFilled: isNowFilled,
        isBloomed: nextFlow.isBloomed(pos),
        flowDelayMs: delayMs,
        isHinted: _activeHint?.pos == pos,
        lockedTapTick: _lockedTapTicks[pos] ?? 0,
      );

      if (notifier.value != nextState) {
        notifier.value = nextState;
      }
    }
  }

  void _refreshSingleHint(GridPos pos, {required bool isHinted}) {
    final notifier = _tileNotifiers[pos];
    if (notifier == null) {
      return;
    }
    final updated = notifier.value.copyWith(isHinted: isHinted);
    if (notifier.value != updated) {
      notifier.value = updated;
    }
  }

  void _disposeTileNotifiers() {
    for (final notifier in _tileNotifiers.values) {
      notifier.dispose();
    }
    _tileNotifiers.clear();
  }

  @override
  void dispose() {
    _disposeTileNotifiers();
    super.dispose();
  }
}
