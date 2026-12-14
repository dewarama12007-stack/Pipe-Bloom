import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:provider/provider.dart';

/// Actions returned from [PauseDialog].
enum PauseDialogAction {
  /// Dismiss pause modal and resume the current level.
  resume,

  /// Restart the current level from move 0.
  restart,

  /// Exit gameplay back to Level Select.
  levelSelect,

  /// Return to Main Menu.
  menu,
}

/// Liquid Glass pause dialog triggered by the HUD pause icon or Android Back.
class PauseDialog extends StatelessWidget {
  /// Creates a [PauseDialog].
  const PauseDialog({
    required this.levelId,
    required this.worldKey,
    super.key,
  });

  /// Current level number (`1..30`).
  final int levelId;

  /// Canonical world key localized through [AppLocalizations.worldName].
  final String worldKey;

  /// Displays [PauseDialog] and resolves the user's chosen action.
  static Future<PauseDialogAction?> show({
    required BuildContext context,
    required int levelId,
    required String worldKey,
  }) {
    return GlassDialog.show<PauseDialogAction>(
      context: context,
      builder: (_) => PauseDialog(levelId: levelId, worldKey: worldKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GlassDialog(
      icon: Icons.pause_circle_rounded,
      iconColor: AppColors.deepTeal,
      title: l10n.pausedTitle,
      message: '${l10n.levelLabel(levelId)} · ${l10n.worldName(worldKey)}',
      content: const _QuickAudioTogglesRow(),
      actions: [
        GlassButton(
          label: l10n.resume,
          icon: Icons.play_arrow_rounded,
          onPressed: () => Navigator.of(context).pop(PauseDialogAction.resume),
        ),
        GlassButton(
          label: l10n.restart,
          variant: GlassButtonVariant.secondary,
          icon: Icons.refresh_rounded,
          onPressed: () => Navigator.of(context).pop(PauseDialogAction.restart),
        ),
        GlassButton(
          label: l10n.exitToLevels,
          variant: GlassButtonVariant.secondary,
          icon: Icons.grid_view_rounded,
          onPressed: () =>
              Navigator.of(context).pop(PauseDialogAction.levelSelect),
        ),
        GlassButton(
          label: l10n.menu,
          variant: GlassButtonVariant.secondary,
          icon: Icons.home_rounded,
          onPressed: () => Navigator.of(context).pop(PauseDialogAction.menu),
        ),
      ],
    );
  }
}

class _QuickAudioTogglesRow extends StatelessWidget {
  const _QuickAudioTogglesRow();

  @override
  Widget build(BuildContext context) {
    SettingsController? settings;
    try {
      settings = context.watch<SettingsController>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        GlassIconButton(
          icon: settings.soundEnabled
              ? Icons.volume_up_rounded
              : Icons.volume_off_rounded,
          tooltip: l10n.soundTitle,
          isHighlighted: settings.soundEnabled,
          playTapSound: false,
          onPressed: () {
            final next = !settings!.soundEnabled;
            settings.setSoundEnabled(next);
            if (next) {
              final audio = AudioService.maybeOf(context);
              if (audio != null) {
                unawaited(audio.playSfx(SoundEffect.buttonTap));
              }
            }
          },
        ),
        GlassIconButton(
          icon: settings.musicEnabled
              ? Icons.music_note_rounded
              : Icons.music_off_rounded,
          tooltip: l10n.musicTitle,
          isHighlighted: settings.musicEnabled,
          onPressed: () => settings!.setMusicEnabled(!settings.musicEnabled),
        ),
        GlassIconButton(
          icon: Icons.vibration_rounded,
          tooltip: l10n.vibrationTitle,
          isHighlighted: settings.vibrationEnabled,
          onPressed: () {
            final next = !settings!.vibrationEnabled;
            settings.setVibrationEnabled(next);
            if (next) {
              AppHaptics.selection(context);
            }
          },
        ),
      ],
    );
  }
}
