import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';
import 'package:pipe_bloom/game/game.dart';

/// Three-tab Liquid Glass selector switching between Pipe Bloom's 3 worlds.
class WorldTabBar extends StatelessWidget {
  /// Creates a [WorldTabBar].
  const WorldTabBar({
    required this.selectedWorldIndex,
    required this.onSelectWorld,
    super.key,
  });

  /// Active zero-based world index (`0..2`).
  final int selectedWorldIndex;

  /// Invoked when the player selects a world tab.
  final ValueChanged<int> onSelectWorld;

  static const List<IconData> _worldIcons = [
    Icons.eco_rounded,
    Icons.water_drop_rounded,
    Icons.local_florist_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.glassFill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        child: Row(
          children: [
            for (var i = 0; i < WorldNames.all.length; i++)
              Expanded(
                child: _WorldTabItem(
                  label: l10n.worldName(WorldNames.all[i]),
                  icon: _worldIcons[i],
                  isSelected: i == selectedWorldIndex,
                  textStyle: theme.textTheme.labelMedium,
                  onTap: () {
                    if (i != selectedWorldIndex) {
                      AppHaptics.selection(context);
                      final audio = AudioService.maybeOf(context);
                      if (audio != null) {
                        unawaited(audio.playSfx(SoundEffect.buttonTap));
                      }
                      onSelectWorld(i);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WorldTabItem extends StatelessWidget {
  const _WorldTabItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.textStyle,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final TextStyle? textStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppSpacing.pressDuration,
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.aquaButtonTop,
                      AppColors.aquaButtonBottom,
                    ],
                  )
                : null,
            border: isSelected
                ? Border.all(color: AppColors.aquaBorder)
                : null,
            boxShadow: isSelected ? AppShadows.iconButton : const [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: AppSpacing.iconXs,
                color: isSelected
                    ? AppColors.deepTeal
                    : AppColors.deepTealMuted,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textStyle?.copyWith(
                  color: isSelected
                      ? AppColors.deepTeal
                      : AppColors.deepTealMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
