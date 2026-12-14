import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/shared/glass/glass_card.dart';

/// Modal Liquid Glass dialog with smooth scale-and-fade entrance animation.
class GlassDialog extends StatelessWidget {
  /// Creates a [GlassDialog].
  const GlassDialog({
    required this.title,
    super.key,
    this.icon,
    this.iconColor,
    this.message,
    this.content,
    this.actions = const [],
  });

  /// Heading displayed at the top of the dialog.
  final String title;

  /// Optional decorative icon above [title].
  final IconData? icon;

  /// Optional tint for [icon] (defaults to theme primary color).
  final Color? iconColor;

  /// Optional readable paragraph body text.
  final String? message;

  /// Optional custom content widget displayed beneath [message].
  final Widget? content;

  /// Action buttons laid out cleanly at the bottom of the dialog.
  final List<Widget> actions;

  /// Displays a [GlassDialog] modally with animated scale and fade transitions.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: AppColors.dialogScrim,
      transitionDuration: AppSpacing.dialogDuration,
      pageBuilder: (dialogContext, _, _) => builder(dialogContext),
      transitionBuilder: (dialogContext, animation, _, child) {
        if (MediaQuery.disableAnimationsOf(dialogContext)) {
          return child;
        }
        final fadeAnim = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        final scaleAnim = animation.drive(
          Tween<double>(
            begin: 0.92,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        );
        return FadeTransition(
          opacity: fadeAnim,
          child: ScaleTransition(
            scale: scaleAnim,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.dialogMaxWidth,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: GlassCard(
              opacity: 0.25,
              shadows: AppShadows.glassDialog,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: AppSpacing.iconLg,
                        color: iconColor ?? theme.colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    Text(
                      title,
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    if (message != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        message!,
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (content != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      content!,
                    ],
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.sm),
                        actions[i],
                      ],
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
