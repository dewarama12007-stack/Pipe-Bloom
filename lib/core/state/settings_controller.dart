import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/storage/progress_repository.dart';

/// Holds user audio, vibration, and language preferences, optionally persisted
/// through [ProgressRepository].
class SettingsController extends ChangeNotifier {
  /// Creates a [SettingsController] with sensible offline defaults.
  SettingsController({
    this._soundEnabled = true,
    this._musicEnabled = true,
    this._vibrationEnabled = true,
    this._locale = AppLocale.en,
    this._repository,
  });

  /// Creates a [SettingsController] hydrated immediately from [repository].
  factory SettingsController.fromRepository(ProgressRepository repository) {
    final saved = repository.loadSettings();
    return SettingsController(
      soundEnabled: saved.soundEnabled,
      musicEnabled: saved.musicEnabled,
      vibrationEnabled: saved.vibrationEnabled,
      locale: saved.locale,
      repository: repository,
    );
  }

  final ProgressRepository? _repository;
  bool _soundEnabled;
  bool _musicEnabled;
  bool _vibrationEnabled;
  AppLocale _locale;

  /// Whether sound effects are enabled.
  bool get soundEnabled => _soundEnabled;

  /// Whether background music is enabled.
  bool get musicEnabled => _musicEnabled;

  /// Whether haptic vibration feedback is enabled.
  bool get vibrationEnabled => _vibrationEnabled;

  /// Currently selected display language (`en` or `id`).
  AppLocale get locale => _locale;

  /// Active localized string bundle matching [locale].
  AppLocalizations get l10n => AppLocalizations.forLocale(_locale);

  /// Updates [soundEnabled], notifies listeners, and persists immediately.
  void setSoundEnabled(bool value) {
    if (_soundEnabled == value) {
      return;
    }
    _soundEnabled = value;
    _persist();
    notifyListeners();
  }

  /// Updates [musicEnabled], notifies listeners, and persists immediately.
  void setMusicEnabled(bool value) {
    if (_musicEnabled == value) {
      return;
    }
    _musicEnabled = value;
    _persist();
    notifyListeners();
  }

  /// Updates [vibrationEnabled], notifies listeners, and persists immediately.
  void setVibrationEnabled(bool value) {
    if (_vibrationEnabled == value) {
      return;
    }
    _vibrationEnabled = value;
    _persist();
    notifyListeners();
  }

  /// Switches display language (`en` / `id`), notifies, and persists immediately.
  void setLocale(AppLocale value) {
    if (_locale == value) {
      return;
    }
    _locale = value;
    _persist();
    notifyListeners();
  }

  void _persist() {
    final repo = _repository;
    if (repo == null) {
      return;
    }
    unawaited(
      repo.saveSettings(
        soundEnabled: _soundEnabled,
        musicEnabled: _musicEnabled,
        vibrationEnabled: _vibrationEnabled,
        locale: _locale,
      ),
    );
  }
}
