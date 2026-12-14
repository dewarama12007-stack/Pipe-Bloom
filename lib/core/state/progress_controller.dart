import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:pipe_bloom/core/storage/progress_repository.dart';
import 'package:pipe_bloom/game/game.dart';

/// Tracks player level unlocks and best earned stars (`1..3`) across all 30
/// Pipe Bloom levels, optionally persisted via [ProgressRepository].
///
/// Enforces sequential progression: only completed levels and the single next
/// unfinished level are unlocked.
class ProgressController extends ChangeNotifier {
  /// Creates a [ProgressController] with Level 1 unlocked by default.
  ProgressController({
    int highestUnlockedLevel = 1,
    Map<int, int> initialStars = const {},
    Set<int> seenTutorialLevels = const {},
    this._repository,
  }) : _highestUnlockedLevel = highestUnlockedLevel.clamp(
         1,
         LevelCatalog.totalLevels,
       ),
       _starsByLevel = Map<int, int>.of(initialStars),
       _seenTutorialLevels = Set<int>.of(seenTutorialLevels);

  /// Creates a [ProgressController] hydrated immediately from [repository].
  factory ProgressController.fromRepository(ProgressRepository repository) {
    final saved = repository.loadProgress();
    return ProgressController(
      highestUnlockedLevel: saved.highestUnlockedLevel,
      initialStars: saved.starsByLevel,
      seenTutorialLevels: saved.seenTutorialLevels,
      repository: repository,
    );
  }

  final ProgressRepository? _repository;
  int _highestUnlockedLevel;
  final Map<int, int> _starsByLevel;
  final Set<int> _seenTutorialLevels;

  /// Highest unlocked level (`1..30`) — also the target for the Menu Play CTA.
  int get latestUnlockedLevel => _highestUnlockedLevel;

  /// Total maximum stars earnable across all levels (`90`).
  int get maxTotalStars => LevelCatalog.totalLevels * 3;

  /// Total stars earned so far across all levels.
  int get totalStarsEarned =>
      _starsByLevel.values.fold(0, (sum, stars) => sum + stars);

  /// Unmodifiable snapshot of earned stars per level ID.
  Map<int, int> get starsByLevel => Map<int, int>.unmodifiable(_starsByLevel);

  /// Returns `true` if [levelId] is currently unlocked for play.
  bool isUnlocked(int levelId) {
    return levelId >= 1 && levelId <= _highestUnlockedLevel;
  }

  /// Returns `true` if [levelId] has been completed at least once.
  bool isCompleted(int levelId) => (_starsByLevel[levelId] ?? 0) > 0;

  /// Returns `true` if [levelId] is the active frontier level to glow in UI.
  bool isCurrentLevel(int levelId) => levelId == _highestUnlockedLevel;

  /// Returns best stars (`0..3`) earned on [levelId].
  int starsFor(int levelId) => _starsByLevel[levelId] ?? 0;

  /// Returns total stars earned within [worldName] (`0..30`).
  int starsForWorld(String worldName) {
    var total = 0;
    for (final level in LevelCatalog.forWorld(worldName)) {
      total += starsFor(level.id);
    }
    return total;
  }

  /// Unmodifiable set of tutorial levels (`1..3`) already seen or skipped.
  Set<int> get seenTutorialLevels => Set<int>.unmodifiable(_seenTutorialLevels);

  /// Returns `true` when [levelId] is in `1..3` and its tutorial has not yet
  /// been seen or skipped.
  bool shouldShowTutorialFor(int levelId) {
    return levelId >= 1 &&
        levelId <= 3 &&
        !_seenTutorialLevels.contains(levelId);
  }

  /// Marks the tutorial for [levelId] as seen and persists immediately.
  void markTutorialSeen(int levelId) {
    if (levelId < 1 || levelId > 3) {
      return;
    }
    if (_seenTutorialLevels.add(levelId)) {
      _persist();
      notifyListeners();
    }
  }

  /// Skips all remaining Level 1–3 tutorials permanently and persists.
  void skipAllTutorials() {
    final added =
        _seenTutorialLevels.add(1) |
        _seenTutorialLevels.add(2) |
        _seenTutorialLevels.add(3);
    if (added) {
      _persist();
      notifyListeners();
    }
  }

  /// Records completion of [levelId] with [stars] (`1..3`), preserving the
  /// highest earned score, unlocking only the next sequential level, and
  /// persisting to local storage.
  void recordLevelWin(int levelId, int stars) {
    if (levelId < 1 || levelId > LevelCatalog.totalLevels) {
      return;
    }

    final clampedStars = stars.clamp(1, 3);
    final previousStars = _starsByLevel[levelId] ?? 0;
    final bestStars = math.max(previousStars, clampedStars);

    var changed = false;
    if (bestStars != previousStars) {
      _starsByLevel[levelId] = bestStars;
      changed = true;
    }

    if (levelId == _highestUnlockedLevel &&
        _highestUnlockedLevel < LevelCatalog.totalLevels) {
      _highestUnlockedLevel = levelId + 1;
      changed = true;
    }

    if (levelId >= 1 && levelId <= 3 && _seenTutorialLevels.add(levelId)) {
      changed = true;
    }

    if (changed) {
      _persist();
      notifyListeners();
    }
  }

  void _persist() {
    final repo = _repository;
    if (repo == null) {
      return;
    }
    unawaited(
      repo.saveProgress(
        highestUnlockedLevel: _highestUnlockedLevel,
        starsByLevel: _starsByLevel,
        seenTutorialLevels: _seenTutorialLevels,
      ),
    );
  }
}
