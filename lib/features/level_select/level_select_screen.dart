import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/constants/app_routes.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/level_select/widgets/level_tile_card.dart';
import 'package:pipe_bloom/features/level_select/widgets/world_tab_bar.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:pipe_bloom/shared/widgets/garden_background.dart';
import 'package:provider/provider.dart';

/// Three-world Level Select screen displaying glass level tiles with flower
/// ratings, locked states, and an aqua glow on the latest unlocked level.
class LevelSelectScreen extends StatefulWidget {
  /// Creates the [LevelSelectScreen].
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int _selectedWorldIndex = 0;
  bool _initializedWorld = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedWorld) {
      return;
    }
    _initializedWorld = true;
    final latestId = context.read<ProgressController>().latestUnlockedLevel;
    _selectedWorldIndex = LevelCatalog.byId(latestId).worldIndex;
  }

  void _openLevel(int levelId) {
    Navigator.pushNamed(context, AppRoutes.gameplay, arguments: levelId);
  }

  void _handleBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.menu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress = context.watch<ProgressController>();
    final worldKey = WorldNames.all[_selectedWorldIndex];
    final levels = LevelCatalog.forWorld(worldKey);
    final worldStars = progress.starsForWorld(worldKey);

    return Scaffold(
      body: GardenBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    GlassTopBar(
                      title: l10n.levelSelectTitle,
                      subtitle: l10n.bloomProgress(
                        progress.totalStarsEarned,
                        progress.maxTotalStars,
                      ),
                      leading: GlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: l10n.back,
                        onPressed: _handleBack,
                      ),
                      actions: [
                        GlassIconButton(
                          icon: Icons.tune_rounded,
                          tooltip: l10n.settings,
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.settings),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    WorldTabBar(
                      selectedWorldIndex: _selectedWorldIndex,
                      onSelectWorld: (index) {
                        setState(() => _selectedWorldIndex = index);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    l10n.worldName(worldKey),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  flex: 2,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          l10n.worldSizeRange(
                                            _selectedWorldIndex,
                                          ),
                                          style: theme.textTheme.labelMedium,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        const Icon(
                                          Icons.local_florist_rounded,
                                          size: AppSpacing.iconXs,
                                          color: AppColors.blossomPink,
                                        ),
                                        const SizedBox(width: AppSpacing.xxs),
                                        Text(
                                          '$worldStars / 30',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                                color: AppColors.deepTeal,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Expanded(
                              child: GridView.builder(
                                key: ValueKey('world_grid_$_selectedWorldIndex'),
                                itemCount: levels.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: AppSpacing.sm,
                                      crossAxisSpacing: AppSpacing.sm,
                                      childAspectRatio: 1.05,
                                    ),
                                itemBuilder: (context, index) {
                                  final level = levels[index];
                                  final unlocked = progress.isUnlocked(level.id);
                                  return LevelTileCard(
                                    key: ValueKey('level_tile_${level.id}'),
                                    levelId: level.id,
                                    isUnlocked: unlocked,
                                    isCurrent: progress.isCurrentLevel(level.id),
                                    stars: progress.starsFor(level.id),
                                    onTap: unlocked
                                        ? () => _openLevel(level.id)
                                        : null,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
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
