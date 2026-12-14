import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/constants/app_routes.dart';
import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:pipe_bloom/shared/widgets/garden_background.dart';
import 'package:provider/provider.dart';

/// Settings screen with Liquid Glass toggles for sound, music, vibration, and
/// live English / Indonesian language switching.
class SettingsScreen extends StatelessWidget {
  /// Creates the [SettingsScreen].
  const SettingsScreen({super.key});

  void _handleBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.menu);
    }
  }

  void _playControlFeedback(BuildContext context) {
    AppHaptics.selection(context);
    final audio = AudioService.maybeOf(context);
    if (audio != null) {
      unawaited(audio.playSfx(SoundEffect.buttonTap));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = context.watch<SettingsController>();

    return Scaffold(
      body: GardenBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: GlassTopBar(
                      title: l10n.settings,
                      subtitle: l10n.settingsSubtitle,
                      leading: GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: l10n.back,
                        onPressed: () => _handleBack(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.audioAndHaptics,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _SettingsToggleRow(
                                icon: Icons.volume_up_rounded,
                                title: l10n.soundTitle,
                                subtitle: l10n.soundSubtitle,
                                value: settings.soundEnabled,
                                onChanged: (enabled) {
                                  settings.setSoundEnabled(enabled);
                                  _playControlFeedback(context);
                                },
                              ),
                              const Divider(color: AppColors.glassBorderSubtle),
                              _SettingsToggleRow(
                                icon: Icons.music_note_rounded,
                                title: l10n.musicTitle,
                                subtitle: l10n.musicSubtitle,
                                value: settings.musicEnabled,
                                onChanged: (enabled) {
                                  settings.setMusicEnabled(enabled);
                                  _playControlFeedback(context);
                                },
                              ),
                              const Divider(color: AppColors.glassBorderSubtle),
                              _SettingsToggleRow(
                                icon: Icons.vibration_rounded,
                                title: l10n.vibrationTitle,
                                subtitle: l10n.vibrationSubtitle,
                                value: settings.vibrationEnabled,
                                onChanged: (enabled) {
                                  settings.setVibrationEnabled(enabled);
                                  _playControlFeedback(context);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.languageSection,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                l10n.languageSubtitle,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              for (var i = 0; i < AppLocale.values.length; i++) ...[
                                if (i > 0) const SizedBox(height: AppSpacing.sm),
                                _LanguageOptionTile(
                                  locale: AppLocale.values[i],
                                  isSelected:
                                      settings.locale == AppLocale.values[i],
                                  onTap: () {
                                    settings.setLocale(AppLocale.values[i]);
                                    _playControlFeedback(context);
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  const _SettingsToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.glassFillHigh,
              borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Icon(
                icon,
                size: AppSpacing.iconMd,
                color: AppColors.deepTeal,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(subtitle, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Switch(
            value: value,
            activeThumbColor: AppColors.deepTeal,
            activeTrackColor: AppColors.waterAqua,
            inactiveThumbColor: AppColors.deepTealMuted,
            inactiveTrackColor: AppColors.glassFillDisabled,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.locale,
    required this.isSelected,
    required this.onTap,
  });

  final AppLocale locale;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: locale.nativeName,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppSpacing.pressDuration,
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.aquaButtonTop,
                      AppColors.aquaButtonBottom,
                    ],
                  )
                : const LinearGradient(
                    colors: [
                      AppColors.glassFillHigh,
                      AppColors.glassFillLow,
                    ],
                  ),
            border: Border.all(
              color: isSelected ? AppColors.aquaBorder : AppColors.glassBorder,
            ),
            boxShadow: isSelected ? AppShadows.iconButton : const [],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  locale.nativeName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.deepTeal,
                  ),
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: AppSpacing.iconMd,
                color: isSelected
                    ? AppColors.deepTeal
                    : AppColors.deepTealMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
