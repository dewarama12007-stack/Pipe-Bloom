import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';

/// Non-blocking Liquid Glass tutorial tip card displayed once for Levels 1–3.
///
/// Sits gracefully above the bottom dock so the live pipe board stays visible
/// and interactive, while providing explicit "Got it" and "Skip" controls.
class TutorialOverlay extends StatelessWidget {
  /// Creates a [TutorialOverlay] for [levelId] (`1..3`).
  const TutorialOverlay({
    required this.levelId,
    required this.onGotIt,
    required this.onSkipAll,
    super.key,
  });

  /// Tutorial level (`1`, `2`, or `3`).
  final int levelId;

  /// Marks this level's tutorial tip as seen.
  final VoidCallback onGotIt;

  /// Skips all remaining Level 1–3 tutorial tips permanently.
  final VoidCallback onSkipAll;

  IconData get _icon {
    return switch (levelId) {
      1 => Icons.touch_app_rounded,
      2 => Icons.water_drop_rounded,
      _ => Icons.local_florist_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      label: '${l10n.tutorialTitle(levelId)}. ${l10n.tutorialMessage(levelId)}',
      child: GlassCard(
        enableBlur: false,
        opacity: 0.25,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.aquaButtonTop,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
                    border: Border.all(color: AppColors.aquaBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: Icon(
                      _icon,
                      size: AppSpacing.iconSm,
                      color: AppColors.deepTeal,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tutorialStepBadge(levelId),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium,
                      ),
                      Text(
                        l10n.tutorialTitle(levelId),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.tutorialMessage(levelId),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.deepTeal,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: GlassButton(
                    label: l10n.tutorialSkip,
                    variant: GlassButtonVariant.secondary,
                    onPressed: onSkipAll,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: GlassButton(
                    label: l10n.tutorialGotIt,
                    onPressed: onGotIt,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
