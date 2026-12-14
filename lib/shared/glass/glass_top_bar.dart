import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/shared/glass/glass_card.dart';

/// Floating Liquid Glass top bar for navigation titles and HUD controls.
///
/// Uses a single blurred [GlassCard] surface spanning the bar width.
class GlassTopBar extends StatelessWidget {
  /// Creates a [GlassTopBar].
  const GlassTopBar({
    required this.title,
    super.key,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.enableBlur = true,
  });

  /// Primary screen or level title.
  final String title;

  /// Optional concise subtitle (e.g. world name or par target).
  final String? subtitle;

  /// Optional leading widget (typically a back or pause [GlassIconButton]).
  final Widget? leading;

  /// Trailing action widgets (e.g. moves pill, settings icons).
  final List<Widget> actions;

  /// Whether to run a `BackdropFilter` blur behind the bar. Disable on
  /// gameplay screens to limit active blurs to the main board tray.
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      borderRadius: AppSpacing.radiusButton,
      opacity: enableBlur ? 0.22 : 0.25,
      enableBlur: enableBlur,
      shadows: AppShadows.glassTopBar,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.sm),
            ] else
              const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: leading == null && actions.isEmpty
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.xs),
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                actions[i],
              ],
            ],
          ],
        ),
      ),
    );
  }
}
