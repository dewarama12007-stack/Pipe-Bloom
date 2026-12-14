import 'package:flutter/widgets.dart';
import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:provider/provider.dart';

/// Simple offline localization layer supporting English (`en`) and Indonesian (`id`).
class AppLocalizations {
  /// Creates an [AppLocalizations] instance for [locale].
  const AppLocalizations(this.locale);

  /// Active language.
  final AppLocale locale;

  /// Static English instance.
  static const AppLocalizations en = AppLocalizations(AppLocale.en);

  /// Static Indonesian instance.
  static const AppLocalizations id = AppLocalizations(AppLocale.id);

  /// Returns the [AppLocalizations] for [locale].
  static AppLocalizations forLocale(AppLocale locale) {
    return locale == AppLocale.id ? id : en;
  }

  /// Resolves the active [AppLocalizations] from the nearest
  /// [SettingsController] in [context], falling back to English if absent.
  static AppLocalizations of(BuildContext context) {
    try {
      return context.select<SettingsController, AppLocalizations>(
        (settings) => settings.l10n,
      );
    } on ProviderNotFoundException {
      return en;
    }
  }

  bool get _isId => locale == AppLocale.id;

  /// Application brand title.
  String get appTitle => 'Pipe Bloom';

  /// Main menu tagline beneath the logo.
  String get menuTagline => _isId
      ? 'Sambungkan pipa, mekarkan taman'
      : 'Connect the pipes, bloom the garden';

  /// Play button label continuing from the latest unlocked level.
  String playLevel(int levelId) =>
      _isId ? 'Main · Level $levelId' : 'Play · Level $levelId';

  /// Menu button label for Level Select.
  String get levels => _isId ? 'Pilih Level' : 'Levels';

  /// Menu & screen title for Settings.
  String get settings => _isId ? 'Pengaturan' : 'Settings';

  /// Debug Design Gallery link label.
  String get designGallery =>
      _isId ? 'Galeri Desain (Debug)' : 'Design Gallery (Debug)';

  /// Debug Design Gallery subtitle.
  String get designGallerySubtitle =>
      _isId ? 'Sistem Liquid Glass' : 'Liquid Glass System';

  /// Total earned blooms summary on menu & level select.
  String bloomProgress(int earned, int total) =>
      _isId ? '$earned / $total Mekar' : '$earned / $total Blooms';

  /// Back navigation button tooltip/label.
  String get back => _isId ? 'Kembali' : 'Back';

  /// Level Select screen title.
  String get levelSelectTitle => _isId ? 'Pilih Level' : 'Level Select';

  /// Short world range metadata (e.g. `4x4 – 5x5`).
  String worldSizeRange(int worldIndex) {
    return switch (worldIndex) {
      0 => '4×4 – 5×5',
      1 => '5×5 – 6×6',
      _ => '6×6 – 7×7',
    };
  }

  /// Localized display name for a canonical [worldKey] from [WorldNames].
  String worldName(String worldKey) {
    if (!_isId) {
      return worldKey;
    }
    return switch (worldKey) {
      WorldNames.springMeadow => 'Padang Musim Semi',
      WorldNames.lotusPond => 'Kolam Teratai',
      WorldNames.sakuraHill => 'Bukit Sakura',
      _ => worldKey,
    };
  }

  /// Short label for a numbered level.
  String levelLabel(int levelId) => 'Level $levelId';

  /// Semantics label for a locked level tile.
  String lockedLevelLabel(int levelId) =>
      _isId ? 'Level $levelId terkunci' : 'Level $levelId locked';

  /// Semantics label for an unlocked level tile.
  String unlockedLevelLabel(int levelId, int stars) => _isId
      ? 'Level $levelId, $stars dari 3 bunga'
      : 'Level $levelId, $stars of 3 blooms';

  /// Gameplay HUD actions.
  String get undo => _isId ? 'Urungkan' : 'Undo';
  String get hint => _isId ? 'Petunjuk' : 'Hint';
  String get restart => _isId ? 'Ulangi' : 'Restart';

  /// Result dialog heading (`Level Complete!` in English).
  String get levelComplete => _isId ? 'Level Selesai!' : 'Level Complete!';

  /// Result dialog subtitle comparing player moves vs level par.
  String movesSummary({
    required String worldKey,
    required int moves,
    required int parMoves,
  }) {
    final localizedWorld = worldName(worldKey);
    return _isId
        ? '$localizedWorld · $moves langkah (Par $parMoves)'
        : '$localizedWorld · $moves moves (Par $parMoves)';
  }

  /// Result dialog buttons.
  String get nextLevel => _isId ? 'Level Berikutnya' : 'Next Level';
  String get replay => _isId ? 'Main Lagi' : 'Replay';
  String get menu => _isId ? 'Menu Utama' : 'Menu';

  /// Settings screen copy.
  String get settingsSubtitle =>
      _isId ? 'Suara, getaran & bahasa' : 'Audio, haptics & language';
  String get audioAndHaptics => _isId ? 'Suara & Getaran' : 'Audio & Haptics';
  String get soundTitle => _isId ? 'Efek Suara' : 'Sound Effects';
  String get soundSubtitle => _isId
      ? 'Suara putar pipa, air & bunga mekar'
      : 'Pipe rotations, water flow & blooms';
  String get musicTitle => _isId ? 'Musik Latar' : 'Music';
  String get musicSubtitle => _isId
      ? 'Melodi taman yang menenangkan'
      : 'Gentle ambient garden melody';
  String get vibrationTitle => _isId ? 'Getaran' : 'Vibration';
  String get vibrationSubtitle => _isId
      ? 'Umpan balik getar saat mengetuk pipa'
      : 'Tactile feedback when tapping pipes';
  String get languageSection => _isId ? 'Bahasa' : 'Language';
  String get languageSubtitle =>
      _isId ? 'Pilih bahasa tampilan aplikasi' : 'Choose app display language';

  /// Pause dialog & navigation copy.
  String get pause => _isId ? 'Jeda' : 'Pause';
  String get pausedTitle => _isId ? 'Permainan Dijeda' : 'Game Paused';
  String get resume => _isId ? 'Lanjutkan' : 'Resume';
  String get exitToLevels => _isId ? 'Pilih Level' : 'Level Select';

  /// Tutorial overlay (Levels 1–3) copy.
  String tutorialStepBadge(int levelId) =>
      _isId ? 'Panduan $levelId / 3' : 'Tip $levelId / 3';

  String tutorialTitle(int levelId) {
    return switch (levelId) {
      1 => _isId ? 'Ketuk untuk Memutar' : 'Tap to Rotate',
      2 => _isId ? 'Sambungkan Aliran Air' : 'Connect the Water',
      _ => _isId ? 'Raih 3 Bunga!' : 'Aim for 3 Blooms!',
    };
  }

  String tutorialMessage(int levelId) {
    return switch (levelId) {
      1 =>
        _isId
            ? 'Ketuk pipa mana saja untuk memutar 90° searah jarum jam dan alirkan air dari keran kuningan ke kuncup bunga.'
            : 'Tap any pipe to rotate it 90° clockwise and guide water from the brass spout to the flower bud.',
      2 =>
        _isId
            ? 'Cocokkan kedua ujung pipa yang terbuka agar air biru mengalir dan memekarkan semua bunga.'
            : 'Match both open ends between neighboring pipes so aqua water flows through and blooms every flower.',
      _ =>
        _isId
            ? 'Selesaikan dalam batas Par langkah untuk 3 bintang. Gunakan Petunjuk atau Urungkan kapan saja.'
            : 'Finish within Par moves for 3 stars. Use Hint or Undo anytime without penalty.',
    };
  }

  String get tutorialGotIt => _isId ? 'Mengerti' : 'Got it';
  String get tutorialSkip => _isId ? 'Lewati' : 'Skip';

  /// Accessible semantic description of a board tile (does not rely on color alone).
  String tileSemanticLabel({
    required PipeType type,
    required int row,
    required int col,
    required bool isLocked,
    required bool isFilled,
    required bool isBloomed,
  }) {
    final typeName = switch (type) {
      PipeType.empty => _isId ? 'Kotak kosong' : 'Empty tile',
      PipeType.straight => _isId ? 'Pipa lurus' : 'Straight pipe',
      PipeType.elbow => _isId ? 'Pipa siku' : 'Elbow pipe',
      PipeType.tee => _isId ? 'Pipa T' : 'Tee pipe',
      PipeType.cross => _isId ? 'Pipa silang' : 'Cross pipe',
      PipeType.source => _isId ? 'Sumber air' : 'Water source',
      PipeType.flower => _isId ? 'Bunga' : 'Flower',
    };
    final posText = _isId
        ? 'baris ${row + 1} kolom ${col + 1}'
        : 'row ${row + 1} column ${col + 1}';
    final status = type == PipeType.flower
        ? (isBloomed
              ? (_isId ? 'mekar' : 'bloomed')
              : (_isId ? 'kuncup' : 'bud'))
        : (isFilled
              ? (_isId ? 'terisi air' : 'filled with water')
              : (_isId ? 'kering' : 'dry'));
    final lockSuffix = isLocked
        ? (_isId ? ', terkunci' : ', locked')
        : '';
    return '$typeName, $posText, $status$lockSuffix';
  }

  /// Accessible description of the HUD move counter and live star meter.
  String hudMetricsSemantics({
    required int moves,
    required int parMoves,
    required int stars,
  }) {
    return _isId
        ? '$moves dari $parMoves langkah par, $stars bintang'
        : '$moves of $parMoves par moves, $stars stars';
  }
}
