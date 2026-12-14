import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/constants/app_routes.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/theme/app_theme.dart';
import 'package:pipe_bloom/core/utils/app_router.dart';
import 'package:provider/provider.dart';

/// Root widget configuring providers, localization, audio lifecycle, theme,
/// and named routing for Pipe Bloom.
class PipeBloomApp extends StatefulWidget {
  /// Creates the [PipeBloomApp].
  const PipeBloomApp({
    super.key,
    this.settingsController,
    this.progressController,
    this.audioService,
  });

  /// Optional externally owned [SettingsController] (e.g. hydrated from storage).
  final SettingsController? settingsController;

  /// Optional externally owned [ProgressController] (e.g. hydrated from storage).
  final ProgressController? progressController;

  /// Optional externally owned [AudioService] (useful for tests/custom backends).
  final AudioService? audioService;

  @override
  State<PipeBloomApp> createState() => _PipeBloomAppState();
}

class _PipeBloomAppState extends State<PipeBloomApp>
    with WidgetsBindingObserver {
  late final SettingsController _settings;
  late final ProgressController _progress;
  late final AudioService _audio;

  late final bool _ownsSettings;
  late final bool _ownsProgress;
  late final bool _ownsAudio;

  @override
  void initState() {
    super.initState();
    _ownsSettings = widget.settingsController == null;
    _ownsProgress = widget.progressController == null;
    _ownsAudio = widget.audioService == null;

    _settings = widget.settingsController ?? SettingsController();
    _progress = widget.progressController ?? ProgressController();
    _audio = widget.audioService ?? AudioService(settings: _settings);

    WidgetsBinding.instance.addObserver(this);
    unawaited(_audio.initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(_audio.handleLifecycleState(state));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsAudio) {
      unawaited(_audio.dispose());
    }
    if (_ownsProgress) {
      _progress.dispose();
    }
    if (_ownsSettings) {
      _settings.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsController>.value(value: _settings),
        ChangeNotifierProvider<ProgressController>.value(value: _progress),
        Provider<AudioService>.value(value: _audio),
      ],
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final locale = context.select<SettingsController, Locale>(
            (settings) => settings.locale.toFlutterLocale(),
          );

          return MaterialApp(
            title: l10n.appTitle,
            locale: locale,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            initialRoute: AppRoutes.menu,
            onGenerateRoute: AppRouter.onGenerateRoute,
            onUnknownRoute: AppRouter.onUnknownRoute,
          );
        },
      ),
    );
  }
}
