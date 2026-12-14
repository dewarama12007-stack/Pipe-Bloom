import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';

/// Displays Pipe Bloom's typography scale and core color swatches on glass.
class GalleryPaletteSection extends StatelessWidget {
  /// Creates a [GalleryPaletteSection].
  const GalleryPaletteSection({super.key});

  static const List<(String, Color)> _swatches = [
    ('Mint', AppColors.mint),
    ('Sky', AppColors.sky),
    ('Lavender', AppColors.lavender),
    ('Aqua', AppColors.waterAqua),
    ('Blossom', AppColors.blossomPink),
    ('Leaf', AppColors.leafGreen),
    ('Brass', AppColors.brass),
    ('Teal', AppColors.deepTeal),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Typography & Palette', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text('Pipe Bloom Display', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'High-contrast deep teal copy stays crisp on translucent glass.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (name, color) in _swatches)
                _ColorSwatchChip(label: name, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

/// Displays `GlassCard` across its 0.12–0.25 translucent opacity range.
class GalleryGlassTiersSection extends StatelessWidget {
  /// Creates a [GalleryGlassTiersSection].
  const GalleryGlassTiersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            'GlassCard Opacity Tiers',
            style: theme.textTheme.titleMedium,
          ),
        ),
        GlassCard(
          opacity: 0.13,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Subtle Glass (0.13)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('28px radius', style: theme.textTheme.labelMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Standard Glass (0.20)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('1px edge', style: theme.textTheme.labelMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          opacity: 0.25,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Luminous Glass (0.25)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text('Top sheen', style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ],
    );
  }
}

/// Displays the 28 / 20 / 16 radii scale alongside a modal dialog launcher.
class GalleryDialogAndRadiiSection extends StatelessWidget {
  /// Creates a [GalleryDialogAndRadiiSection].
  const GalleryDialogAndRadiiSection({
    required this.onOpenDialog,
    super.key,
  });

  /// Callback triggered when the user taps the dialog preview button.
  final VoidCallback onOpenDialog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dialog & Radii Scale', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '8pt grid with 28px panels, 20px buttons, and 16px tiles.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: [
              Expanded(
                child: _RadiusBadge(
                  label: 'Panel 28',
                  radius: AppSpacing.radiusPanel,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _RadiusBadge(
                  label: 'Button 20',
                  radius: AppSpacing.radiusButton,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _RadiusBadge(
                  label: 'Tile 16',
                  radius: AppSpacing.radiusTile,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GlassButton(
            label: 'Open Sample GlassDialog',
            icon: Icons.open_in_new_rounded,
            onPressed: onOpenDialog,
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchChip extends StatelessWidget {
  const _ColorSwatchChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = color == AppColors.deepTeal;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isDark ? AppColors.pureWhite : AppColors.deepTeal,
          ),
        ),
      ),
    );
  }
}

class _RadiusBadge extends StatelessWidget {
  const _RadiusBadge({required this.label, required this.radius});

  final String label;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.glassFill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: SizedBox(
        height: AppSpacing.swatchHeight,
        child: Center(
          child: Text(label, style: theme.textTheme.labelMedium),
        ),
      ),
    );
  }
}
