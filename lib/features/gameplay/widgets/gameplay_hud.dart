import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/gameplay/controller/game_controller.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:provider/provider.dart';

/// Top Liquid Glass HUD showing pause button, localized level title, flower
/// counter, moves vs par, and live 3-star meter.
///
/// Wrapped in a [RepaintBoundary] with `enableBlur: false` so active gameplay
/// limits `BackdropFilter` strictly to the primary board tray.
class GameplayTopHud extends StatelessWidget {
  /// Creates the [GameplayTopHud].
  const GameplayTopHud({
    required this.onPause,
    super.key,
  });

  /// Callback invoked when the pause button is pressed.
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return RepaintBoundary(
      child: Selector<GameController, (int, String, int, int, int, int, int)>(
        selector: (_, c) => (
          c.level.id,
          c.level.worldName,
          c.moves,
          c.parMoves,
          c.currentStars,
          c.bloomedCount,
          c.totalFlowers,
        ),
        builder: (context, hud, _) {
          final (levelId, worldKey, moves, par, stars, bloomed, total) = hud;

          return GlassTopBar(
            enableBlur: false,
            title: l10n.levelLabel(levelId),
            subtitle: '${l10n.worldName(worldKey)} · $bloomed/$total',
            leading: GlassIconButton(
              icon: Icons.pause_rounded,
              tooltip: l10n.pause,
              onPressed: onPause,
            ),
            actions: [
              _MovesAndStarsPill(
                moves: moves,
                parMoves: par,
                stars: stars,
                semanticLabel: l10n.hudMetricsSemantics(
                  moves: moves,
                  parMoves: par,
                  stars: stars,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MovesAndStarsPill extends StatelessWidget {
  const _MovesAndStarsPill({
    required this.moves,
    required this.parMoves,
    required this.stars,
    required this.semanticLabel,
  });

  final int moves;
  final int parMoves;
  final int stars;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.glassFillHigh,
          borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$moves / $parMoves',
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.deepTeal,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 1; i <= 3; i++)
                      Icon(
                        Icons.star_rounded,
                        size: AppSpacing.iconXs,
                        color: i <= stars
                            ? AppColors.brass
                            : AppColors.starInactive,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom Liquid Glass action dock providing Undo, Hint, and Restart controls.
///
/// Uses `enableBlur: false` and a [RepaintBoundary] for 60fps gameplay, and
/// scales gracefully under large accessibility font sizes on 360px screens.
class GameplayBottomDock extends StatelessWidget {
  /// Creates the [GameplayBottomDock].
  const GameplayBottomDock({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return RepaintBoundary(
      child: Selector<GameController, (bool, bool, bool)>(
        selector: (_, c) => (c.canUndo, c.isWon, c.activeHint != null),
        builder: (context, state, _) {
          final (canUndo, isWon, hasHint) = state;
          final controller = context.read<GameController>();

          return GlassCard(
            enableBlur: false,
            opacity: 0.25,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DockAction(
                    icon: Icons.undo_rounded,
                    label: l10n.undo,
                    playTapSound: false,
                    onPressed: canUndo && !isWon
                        ? () {
                            controller.undo();
                            final audio = AudioService.maybeOf(context);
                            if (audio != null) {
                              unawaited(audio.playSfx(SoundEffect.undo));
                            }
                          }
                        : null,
                  ),
                ),
                Expanded(
                  child: _DockAction(
                    icon: Icons.lightbulb_rounded,
                    label: l10n.hint,
                    isHighlighted: hasHint,
                    playTapSound: false,
                    onPressed: isWon
                        ? null
                        : () {
                            final hint = controller.requestHint();
                            final audio = AudioService.maybeOf(context);
                            if (hint != null && audio != null) {
                              unawaited(audio.playSfx(SoundEffect.hint));
                            }
                          },
                  ),
                ),
                Expanded(
                  child: _DockAction(
                    icon: Icons.refresh_rounded,
                    label: l10n.restart,
                    onPressed: controller.restart,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DockAction extends StatelessWidget {
  const _DockAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isHighlighted = false,
    this.playTapSound = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isHighlighted;
  final bool playTapSound;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = onPressed == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassIconButton(
          icon: icon,
          tooltip: label,
          isHighlighted: isHighlighted,
          playTapSound: playTapSound,
          onPressed: onPressed,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: disabled ? AppColors.deepTealDisabled : AppColors.deepTeal,
          ),
        ),
      ],
    );
  }
}
