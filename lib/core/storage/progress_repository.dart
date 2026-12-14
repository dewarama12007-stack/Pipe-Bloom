import 'dart:convert';
import 'dart:math' as math;

import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted snapshot of player level unlocks and earned stars.
class SavedProgress {
  /// Creates a [SavedProgress].
  const SavedProgress({
    required this.highestUnlockedLevel,
    required this.starsByLevel,
    this.seenTutorialLevels = const {},
  });

  /// Default first-launch progress (Level 1 unlocked, zero stars).
  static const SavedProgress initial = SavedProgress(
    highestUnlockedLevel: 1,
    starsByLevel: {},
  );

  /// Highest unlocked 1-based level ID (`1..30`).
  final int highestUnlockedLevel;

  /// Map of 1-based level ID -> best stars earned (`1..3`).
  final Map<int, int> starsByLevel;

  /// Set of tutorial level IDs (`1..3`) already seen or skipped by the player.
  final Set<int> seenTutorialLevels;
}

/// Persisted snapshot of audio, vibration, and language settings.
class SavedSettings {
  /// Creates a [SavedSettings].
  const SavedSettings({
    required this.soundEnabled,
    required this.musicEnabled,
    required this.vibrationEnabled,
    required this.locale,
  });

  /// Default first-launch preferences.
  static const SavedSettings defaults = SavedSettings(
    soundEnabled: true,
    musicEnabled: true,
    vibrationEnabled: true,
    locale: AppLocale.en,
  );

  /// Whether short sound effects are enabled.
  final bool soundEnabled;

  /// Whether looping background music is enabled.
  final bool musicEnabled;

  /// Whether haptic vibration feedback is enabled.
  final bool vibrationEnabled;

  /// Selected display language (`en` or `id`).
  final AppLocale locale;
}

/// Local offline storage repository backed by [SharedPreferences].
///
/// Handles first-launch defaults and safely recovers from corrupted or
/// malformed stored values without throwing.
class ProgressRepository {
  /// Creates a [ProgressRepository] wrapping [prefs].
  const ProgressRepository(this._prefs);

  /// Storage key for schema version.
  static const String keySchemaVersion = 'pipe_bloom.schema_version';

  /// Storage key for highest unlocked level ID (`1..30`).
  static const String keyUnlockedLevel = 'pipe_bloom.unlocked_level';

  /// Storage key for JSON-encoded level stars map.
  static const String keyStarsByLevel = 'pipe_bloom.stars_by_level';

  /// Storage key for JSON-encoded seen tutorial level IDs (`1..3`).
  static const String keySeenTutorials = 'pipe_bloom.seen_tutorials';

  /// Storage key for sound effects toggle.
  static const String keySoundEnabled = 'pipe_bloom.sound_enabled';

  /// Storage key for background music toggle.
  static const String keyMusicEnabled = 'pipe_bloom.music_enabled';

  /// Storage key for vibration toggle.
  static const String keyVibrationEnabled = 'pipe_bloom.vibration_enabled';

  /// Storage key for language code (`'en'` or `'id'`).
  static const String keyLocale = 'pipe_bloom.locale';

  static const int _currentSchemaVersion = 1;

  final SharedPreferences _prefs;

  /// Initializes a [ProgressRepository] using [SharedPreferences.getInstance].
  static Future<ProgressRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ProgressRepository(prefs);
  }

  /// Loads saved progression, recovering safely from first launch or corrupt
  /// storage entries.
  SavedProgress loadProgress() {
    final stars = _decodeStars(_safeGetString(keyStarsByLevel));
    final seenTutorials = _decodeSeenTutorials(
      _safeGetString(keySeenTutorials),
    );
    final rawUnlocked = _safeGetInt(keyUnlockedLevel) ?? 1;

    var unlocked = rawUnlocked.clamp(1, LevelCatalog.totalLevels);
    for (final completedId in stars.keys) {
      final requiredUnlock = (completedId + 1).clamp(
        1,
        LevelCatalog.totalLevels,
      );
      unlocked = math.max(unlocked, requiredUnlock);
    }

    return SavedProgress(
      highestUnlockedLevel: unlocked,
      starsByLevel: Map<int, int>.unmodifiable(stars),
      seenTutorialLevels: Set<int>.unmodifiable(seenTutorials),
    );
  }

  /// Persists the player's unlocked frontier, best earned stars per level,
  /// and seen tutorial tips.
  Future<void> saveProgress({
    required int highestUnlockedLevel,
    required Map<int, int> starsByLevel,
    Set<int>? seenTutorialLevels,
  }) async {
    final clampedUnlocked = highestUnlockedLevel.clamp(
      1,
      LevelCatalog.totalLevels,
    );
    final encodedStars = <String, int>{};
    for (final entry in starsByLevel.entries) {
      if (entry.key >= 1 &&
          entry.key <= LevelCatalog.totalLevels &&
          entry.value >= 1) {
        encodedStars['${entry.key}'] = entry.value.clamp(1, 3);
      }
    }

    await _prefs.setInt(keySchemaVersion, _currentSchemaVersion);
    await _prefs.setInt(keyUnlockedLevel, clampedUnlocked);
    await _prefs.setString(keyStarsByLevel, jsonEncode(encodedStars));
    if (seenTutorialLevels != null) {
      final validTutorials = seenTutorialLevels
          .where((id) => id >= 1 && id <= 3)
          .toList()
        ..sort();
      await _prefs.setString(keySeenTutorials, jsonEncode(validTutorials));
    }
  }

  /// Loads saved audio, vibration, and language settings with safe defaults.
  SavedSettings loadSettings() {
    final sound = _safeGetBool(keySoundEnabled) ?? true;
    final music = _safeGetBool(keyMusicEnabled) ?? true;
    final vibration = _safeGetBool(keyVibrationEnabled) ?? true;
    final localeCode = _safeGetString(keyLocale);
    final locale = localeCode == AppLocale.id.code
        ? AppLocale.id
        : AppLocale.en;

    return SavedSettings(
      soundEnabled: sound,
      musicEnabled: music,
      vibrationEnabled: vibration,
      locale: locale,
    );
  }

  /// Persists audio, vibration, and language settings.
  Future<void> saveSettings({
    required bool soundEnabled,
    required bool musicEnabled,
    required bool vibrationEnabled,
    required AppLocale locale,
  }) async {
    await _prefs.setInt(keySchemaVersion, _currentSchemaVersion);
    await _prefs.setBool(keySoundEnabled, soundEnabled);
    await _prefs.setBool(keyMusicEnabled, musicEnabled);
    await _prefs.setBool(keyVibrationEnabled, vibrationEnabled);
    await _prefs.setString(keyLocale, locale.code);
  }

  /// Removes all Pipe Bloom keys from local storage.
  Future<void> clearAll() async {
    await _prefs.remove(keySchemaVersion);
    await _prefs.remove(keyUnlockedLevel);
    await _prefs.remove(keyStarsByLevel);
    await _prefs.remove(keySeenTutorials);
    await _prefs.remove(keySoundEnabled);
    await _prefs.remove(keyMusicEnabled);
    await _prefs.remove(keyVibrationEnabled);
    await _prefs.remove(keyLocale);
  }

  Map<int, int> _decodeStars(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return {};
      }
      final result = <int, int>{};
      for (final entry in decoded.entries) {
        final levelId = int.tryParse(entry.key);
        final rawValue = entry.value;
        if (levelId == null ||
            levelId < 1 ||
            levelId > LevelCatalog.totalLevels) {
          continue;
        }
        if (rawValue is int && rawValue >= 1) {
          result[levelId] = rawValue.clamp(1, 3);
        }
      }
      return result;
    } on Object {
      return {};
    }
  }

  Set<int> _decodeSeenTutorials(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List<dynamic>) {
        return {};
      }
      return {
        for (final item in decoded)
          if (item is int && item >= 1 && item <= 3) item,
      };
    } on Object {
      return {};
    }
  }

  int? _safeGetInt(String key) {
    try {
      return _prefs.getInt(key);
    } on Object {
      return null;
    }
  }

  bool? _safeGetBool(String key) {
    try {
      return _prefs.getBool(key);
    } on Object {
      return null;
    }
  }

  String? _safeGetString(String key) {
    try {
      return _prefs.getString(key);
    } on Object {
      return null;
    }
  }
}
