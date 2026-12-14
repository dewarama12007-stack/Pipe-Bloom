import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/design_gallery/gallery_sections.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:pipe_bloom/shared/widgets/garden_background.dart';

/// Debug showcase displaying every Liquid Glass component, state, and token.
class DesignGalleryScreen extends StatefulWidget {
  /// Creates the [DesignGalleryScreen].
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  int _primaryTaps = 0;
  String _lastAction = 'Tap any control to test tactile feedback';

  Future<void> _openSampleDialog() {
    return GlassDialog.show<void>(
      context: context,
      builder: (dialogContext) => GlassDialog(
        icon: Icons.local_florist_rounded,
        iconColor: AppColors.blossomPink,
        title: 'Garden Bloomed!',
        message:
            'Frosted glass panels keep deep teal typography crisp and legible '
            'over animated pastel garden backgrounds.',
        actions: [
          GlassButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          GlassButton(
            label: 'Replay Level',
            variant: GlassButtonVariant.secondary,
            icon: Icons.refresh_rounded,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final canPop = Navigator.canPop(context);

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
                      title: l10n.designGallery,
                      subtitle: l10n.designGallerySubtitle,
                      leading: canPop
                          ? GlassIconButton(
                              icon: Icons.arrow_back_rounded,
                              tooltip: l10n.back,
                              onPressed: () => Navigator.maybePop(context),
                            )
                          : null,
                      actions: [
                        GlassIconButton(
                          icon: Icons.auto_awesome_rounded,
                          tooltip: 'Preview GlassDialog',
                          isHighlighted: true,
                          onPressed: _openSampleDialog,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        const GalleryPaletteSection(),
                        const SizedBox(height: AppSpacing.md),
                        const GalleryGlassTiersSection(),
                        const SizedBox(height: AppSpacing.md),
                        _buildButtonsCard(theme),
                        const SizedBox(height: AppSpacing.md),
                        _buildIconButtonsCard(theme),
                        const SizedBox(height: AppSpacing.md),
                        GalleryDialogAndRadiiSection(
                          onOpenDialog: _openSampleDialog,
                        ),
                        const SizedBox(height: AppSpacing.lg),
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

  Widget _buildButtonsCard(ThemeData theme) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('GlassButton States', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(_lastAction, style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.md),
          GlassButton(
            label: _primaryTaps == 0
                ? 'Primary Aqua Button'
                : 'Primary Aqua Button ($_primaryTaps)',
            icon: Icons.play_arrow_rounded,
            onPressed: () {
              setState(() {
                _primaryTaps++;
                _lastAction = 'Primary tapped ($_primaryTaps)';
              });
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          const GlassButton(
            label: 'Primary Disabled',
            icon: Icons.lock_rounded,
            onPressed: null,
          ),
          const SizedBox(height: AppSpacing.sm),
          GlassButton(
            label: 'Secondary Glass Button',
            variant: GlassButtonVariant.secondary,
            icon: Icons.grid_view_rounded,
            onPressed: () {
              setState(() => _lastAction = 'Secondary button tapped');
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          const GlassButton(
            label: 'Secondary Disabled',
            variant: GlassButtonVariant.secondary,
            onPressed: null,
          ),
        ],
      ),
    );
  }

  Widget _buildIconButtonsCard(ThemeData theme) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GlassIconButton (48px Circular)',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              GlassIconButton(
                icon: Icons.undo_rounded,
                tooltip: 'Undo',
                onPressed: () => setState(() => _lastAction = 'Undo tapped'),
              ),
              GlassIconButton(
                icon: Icons.lightbulb_rounded,
                tooltip: 'Hint',
                isHighlighted: true,
                onPressed: () => setState(() => _lastAction = 'Hint tapped'),
              ),
              GlassIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Restart',
                onPressed: () => setState(() => _lastAction = 'Restart tapped'),
              ),
              GlassIconButton(
                icon: Icons.tune_rounded,
                tooltip: 'Settings',
                onPressed: () => setState(() => _lastAction = 'Settings tapped'),
              ),
              const GlassIconButton(
                icon: Icons.undo_rounded,
                tooltip: 'Undo Disabled',
                onPressed: null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
