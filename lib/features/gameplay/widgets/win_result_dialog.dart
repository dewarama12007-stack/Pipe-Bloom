import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';

/// User choices returned from [WinResultDialog].
enum WinDialogAction {
  /// Load the next level in sequence.
  nextLevel,

  /// Restart the completed level for a better star score.
  replay,

  /// Return to the Main Menu screen.
  menu,
}

/// Liquid Glass victory modal displaying "Level Complete!", animated stars,
/// moves vs par, and Next Level / Replay / Menu buttons.
class WinResultDialog extends StatelessWidget {
  /// Creates a [WinResultDialog].
  const WinResultDialog({
    required this.levelId,
    required this.worldName,
    required this.moves,
    required this.parMoves,
    required this.stars,
    required this.hasNextLevel,
    super.key,
  });

  /// Completed level number (`1..30`).
  final int levelId;

  /// Canonical world key (localized via [AppLocalizations.worldName]).
  final String worldName;

  /// Total moves used to solve the level.
  final int moves;

  /// Target par moves for 3 stars.
  final int parMoves;

  /// Earned stars (`1..3`).
  final int stars;

  /// Whether another level follows [levelId].
  final bool hasNextLevel;

  /// Presents [WinResultDialog] and returns the player's selected action.
  static Future<WinDialogAction?> show({
    required BuildContext context,
    required int levelId,
    required String worldName,
    required int moves,
    required int parMoves,
    required int stars,
    required bool hasNextLevel,
  }) {
    return GlassDialog.show<WinDialogAction>(
      context: context,
      barrierDismissible: false,
      builder: (_) => WinResultDialog(
        levelId: levelId,
        worldName: worldName,
        moves: moves,
        parMoves: parMoves,
        stars: stars,
        hasNextLevel: hasNextLevel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GlassDialog(
      icon: Icons.local_florist_rounded,
      iconColor: AppColors.blossomPink,
      title: l10n.levelComplete,
      message: l10n.movesSummary(
        worldKey: worldName,
        moves: moves,
        parMoves: parMoves,
      ),
      content: _AnimatedStarTrophyRow(stars: stars),
      actions: [
        if (hasNextLevel)
          GlassButton(
            label: l10n.nextLevel,
            icon: Icons.arrow_forward_rounded,
            onPressed: () =>
                Navigator.of(context).pop(WinDialogAction.nextLevel),
          ),
        GlassButton(
          label: l10n.replay,
          variant: hasNextLevel
              ? GlassButtonVariant.secondary
              : GlassButtonVariant.primary,
          icon: Icons.refresh_rounded,
          onPressed: () => Navigator.of(context).pop(WinDialogAction.replay),
        ),
        GlassButton(
          label: l10n.menu,
          variant: GlassButtonVariant.secondary,
          icon: Icons.home_rounded,
          onPressed: () => Navigator.of(context).pop(WinDialogAction.menu),
        ),
      ],
    );
  }
}

class _AnimatedStarTrophyRow extends StatefulWidget {
  const _AnimatedStarTrophyRow({required this.stars});

  final int stars;

  @override
  State<_AnimatedStarTrophyRow> createState() => _AnimatedStarTrophyRowState();
}

class _AnimatedStarTrophyRowState extends State<_AnimatedStarTrophyRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.starPopDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 1; i <= 3; i++) _buildStar(i),
          ],
        );
      },
    );
  }

  Widget _buildStar(int index) {
    final earned = index <= widget.stars;
    final start = (index - 1) * 0.24;
    final end = (start + 0.52).clamp(0.0, 1.0);
    final raw = Interval(
      start,
      end,
      curve: Curves.easeOutBack,
    ).transform(_controller.value);
    final scale = earned ? raw.clamp(0.0, 1.25) : 1.0;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xs,
        right: AppSpacing.xs,
        bottom: index == 2 ? AppSpacing.xs : 0,
      ),
      child: Transform.scale(
        scale: scale,
        child: Icon(
          Icons.star_rounded,
          size: index == 2
              ? AppSpacing.starDialogSize + AppSpacing.xs
              : AppSpacing.starDialogSize,
          color: earned ? AppColors.brass : AppColors.starInactive,
        ),
      ),
    );
  }
}
