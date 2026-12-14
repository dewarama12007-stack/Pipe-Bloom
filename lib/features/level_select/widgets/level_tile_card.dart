import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';

/// Glass tile inside the Level Select grid representing one level (`1..30`).
///
/// Renders 1–3 earned flower icons for unlocked levels, a padlock for locked
/// levels, and a glowing aqua highlight on the current unfinished level.
/// Omits `BackdropFilter` so scrolling grids remain locked at 60–120fps.
class LevelTileCard extends StatefulWidget {
  /// Creates a [LevelTileCard].
  const LevelTileCard({
    required this.levelId,
    required this.isUnlocked,
    required this.isCurrent,
    required this.stars,
    required this.onTap,
    super.key,
  });

  /// 1-based level number.
  final int levelId;

  /// Whether the player can open this level.
  final bool isUnlocked;

  /// Whether this is the latest unlocked frontier level (displays aqua glow).
  final bool isCurrent;

  /// Best stars earned (`0..3`), displayed as 3 flower icons.
  final int stars;

  /// Callback triggered when tapped (ignored if locked).
  final VoidCallback? onTap;

  @override
  State<LevelTileCard> createState() => _LevelTileCardState();
}

class _LevelTileCardState extends State<LevelTileCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!widget.isUnlocked || _isPressed == value) {
      return;
    }
    setState(() => _isPressed = value);
  }

  void _handleTap() {
    final audio = AudioService.maybeOf(context);
    if (!widget.isUnlocked || widget.onTap == null) {
      if (!widget.isUnlocked) {
        AppHaptics.selection(context);
        if (audio != null) {
          unawaited(audio.playSfx(SoundEffect.locked));
        }
      }
      return;
    }
    AppHaptics.light(context);
    if (audio != null) {
      unawaited(audio.playSfx(SoundEffect.buttonTap));
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final semanticsLabel = widget.isUnlocked
        ? l10n.unlockedLevelLabel(widget.levelId, widget.stars)
        : l10n.lockedLevelLabel(widget.levelId);

    final gradientColors = !widget.isUnlocked
        ? const [AppColors.glassFillDisabled, AppColors.glassFillDisabled]
        : widget.isCurrent
        ? const [AppColors.aquaButtonTop, AppColors.aquaButtonBottom]
        : const [AppColors.glassFillHigh, AppColors.glassFillLow];

    final borderColor = !widget.isUnlocked
        ? AppColors.glassBorderSubtle
        : widget.isCurrent
        ? AppColors.aquaBorder
        : AppColors.glassBorder;

    final shadows = !widget.isUnlocked
        ? const <BoxShadow>[]
        : widget.isCurrent
        ? AppShadows.primaryButton
        : AppShadows.iconButton;

    return Semantics(
      button: widget.isUnlocked,
      enabled: widget.isUnlocked,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedScale(
          scale: _isPressed ? AppSpacing.buttonPressScale : 1,
          duration: AppSpacing.pressDuration,
          curve: Curves.easeOutCubic,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: Border.all(
                color: borderColor,
                width: widget.isCurrent
                    ? AppSpacing.borderMedium
                    : AppSpacing.borderThin,
              ),
              boxShadow: shadows,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${widget.levelId}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: widget.isUnlocked
                            ? AppColors.deepTeal
                            : AppColors.deepTealDisabled,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    if (!widget.isUnlocked)
                      const Icon(
                        Icons.lock_rounded,
                        size: AppSpacing.iconSm,
                        color: AppColors.deepTealDisabled,
                      )
                    else
                      _FlowerRatingRow(
                        stars: widget.stars,
                        isCurrent: widget.isCurrent,
                      ),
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

class _FlowerRatingRow extends StatelessWidget {
  const _FlowerRatingRow({
    required this.stars,
    required this.isCurrent,
  });

  final int stars;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final earnedColor = isCurrent ? AppColors.deepTeal : AppColors.blossomPink;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++)
          Icon(
            Icons.local_florist_rounded,
            size: AppSpacing.iconXs,
            color: i <= stars ? earnedColor : AppColors.starInactive,
          ),
      ],
    );
  }
}
