import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/constants/app_routes.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/menu/widgets/pipe_bloom_logo.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:pipe_bloom/shared/widgets/garden_background.dart';
import 'package:provider/provider.dart';

/// Pipe Bloom Main Menu screen featuring the petal-accent logo, bloom progress
/// pill, and Liquid Glass navigation controls.
class MenuScreen extends StatelessWidget {
  /// Creates the [MenuScreen].
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress = context.watch<ProgressController>();
    final latestLevel = progress.latestUnlockedLevel;

    return Scaffold(
      body: GardenBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PipeBloomLogo(),
                    const SizedBox(height: AppSpacing.lg),
                    _BloomSummaryBadge(
                      label: l10n.bloomProgress(
                        progress.totalStarsEarned,
                        progress.maxTotalStars,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GlassCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GlassButton(
                            label: l10n.playLevel(latestLevel),
                            icon: Icons.play_arrow_rounded,
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.gameplay,
                              arguments: latestLevel,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GlassButton(
                            label: l10n.levels,
                            variant: GlassButtonVariant.secondary,
                            icon: Icons.grid_view_rounded,
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.levelSelect,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GlassButton(
                            label: l10n.settings,
                            variant: GlassButtonVariant.secondary,
                            icon: Icons.tune_rounded,
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.settings,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.designGallery,
                        ),
                        child: Text(
                          l10n.designGallery,
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BloomSummaryBadge extends StatelessWidget {
  const _BloomSummaryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.glassFillHigh,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_florist_rounded,
              size: AppSpacing.iconSm,
              color: AppColors.blossomPink,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.deepTeal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
