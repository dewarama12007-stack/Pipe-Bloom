import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';

/// Recessed rounded tile cell slot rendered underneath each pipe on the board.
class TileSlotBackdrop extends StatelessWidget {
  /// Creates a [TileSlotBackdrop].
  const TileSlotBackdrop({
    required this.isLocked,
    required this.isHinted,
    required this.isFilled,
    super.key,
  });

  /// Whether this tile is a locked intermediate anchor pipe.
  final bool isLocked;

  /// Whether this tile is actively highlighted by the Hint control.
  final bool isHinted;

  /// Whether water currently flows through this tile.
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final fill = isLocked
        ? AppColors.tileSlotLockedFill
        : AppColors.tileSlotFill;
    final borderColor = isHinted
        ? AppColors.waterAqua
        : isFilled
        ? AppColors.aquaBorder
        : AppColors.tileSlotBorder;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs * 0.5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusTile),
          border: Border.all(
            color: borderColor,
            width: isHinted ? AppSpacing.borderMedium : AppSpacing.borderThin,
          ),
          boxShadow: isHinted
              ? const [
                  BoxShadow(
                    color: AppColors.aquaGlow,
                    blurRadius: AppSpacing.sm,
                  ),
                ]
              : const [],
        ),
      ),
    );
  }
}

/// Small upright brass padlock pin shown on locked intermediate pipes.
class LockPinBadge extends StatelessWidget {
  /// Creates a [LockPinBadge].
  const LockPinBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.lockBadgeFill,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.deepTeal),
      ),
      child: const SizedBox(
        width: AppSpacing.lockBadgeSize,
        height: AppSpacing.lockBadgeSize,
        child: Icon(
          Icons.lock_rounded,
          size: AppSpacing.iconXs * 0.72,
          color: AppColors.deepTeal,
        ),
      ),
    );
  }
}
