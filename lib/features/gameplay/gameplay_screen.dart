import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/constants/app_routes.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/gameplay/controller/game_controller.dart';
import 'package:pipe_bloom/features/gameplay/painters/petal_celebration_overlay.dart';
import 'package:pipe_bloom/features/gameplay/widgets/gameplay_hud.dart';
import 'package:pipe_bloom/features/gameplay/widgets/pause_dialog.dart';
import 'package:pipe_bloom/features/gameplay/widgets/pipe_board.dart';
import 'package:pipe_bloom/features/gameplay/widgets/tutorial_overlay.dart';
import 'package:pipe_bloom/features/gameplay/widgets/win_result_dialog.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:pipe_bloom/shared/widgets/garden_background.dart';
import 'package:provider/provider.dart';

/// Main interactive Pipe Bloom gameplay screen with tutorial tips (Levels 1–3),
/// pause dialog + Android Back interception, subtle parallax, and 60fps polish.
class GameplayScreen extends StatefulWidget {
  /// Creates the [GameplayScreen].
  const GameplayScreen({
    super.key,
    this.initialLevelId,
    this.initialLevel,
    this.celebrationDelay,
    this.onTileBuild,
  });

  /// Optional 1-based level ID to load (falls back to route arguments or `1`).
  final int? initialLevelId;

  /// Optional explicit [Level] instance (useful for previews and tests).
  final Level? initialLevel;

  /// Optional override for the pre-dialog celebration beat duration.
  final Duration? celebrationDelay;

  /// Optional test hook invoked whenever a single tile `(row, col)` rebuilds.
  @visibleForTesting
  final void Function(int row, int col)? onTileBuild;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  GameController? _controller;
  Timer? _winDialogTimer;
  final ValueNotifier<Offset> _parallaxOffset = ValueNotifier(Offset.zero);

  int _handledWinCount = 0;
  int _celebrationTick = 0;
  bool _isPauseDialogOpen = false;
  bool _isWinDialogOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) {
      return;
    }

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final resolvedId =
        widget.initialLevelId ?? (routeArgs is int ? routeArgs : 1);

    _controller = GameController(
      initialLevelId: resolvedId,
      initialLevel: widget.initialLevel,
    )..addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(GameplayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialLevel != null &&
        widget.initialLevel != oldWidget.initialLevel) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller?.loadLevel(widget.initialLevel!);
        }
      });
    } else if (widget.initialLevelId != null &&
        widget.initialLevelId != oldWidget.initialLevelId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller?.loadLevelById(widget.initialLevelId!);
        }
      });
    }
  }

  ProgressController? _maybeProgress() {
    try {
      return context.read<ProgressController>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _onControllerChanged() {
    final controller = _controller;
    if (controller == null) {
      return;
    }

    if (controller.winEventCount > _handledWinCount) {
      _handledWinCount = controller.winEventCount;
      _maybeProgress()?.recordLevelWin(
        controller.level.id,
        controller.earnedStars ?? 1,
      );
      _startWinCelebration(controller);
    } else if (!controller.isWon) {
      _winDialogTimer?.cancel();
    }
  }

  void _startWinCelebration(GameController controller) {
    _winDialogTimer?.cancel();
    setState(() => _celebrationTick = controller.winEventCount);

    final delay = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : (widget.celebrationDelay ?? AppSpacing.celebrationDelay);

    if (delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_showWinDialog(controller));
      });
      return;
    }

    _winDialogTimer = Timer(delay, () {
      unawaited(_showWinDialog(controller));
    });
  }

  Future<void> _showWinDialog(GameController controller) async {
    if (!mounted || !controller.isWon || _isWinDialogOpen) {
      return;
    }

    _isWinDialogOpen = true;
    final action = await WinResultDialog.show(
      context: context,
      levelId: controller.level.id,
      worldName: controller.level.worldName,
      moves: controller.moves,
      parMoves: controller.parMoves,
      stars: controller.earnedStars ?? 1,
      hasNextLevel: controller.hasNextLevel,
    );
    _isWinDialogOpen = false;

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case WinDialogAction.nextLevel:
        controller.loadNextLevel();
      case WinDialogAction.replay:
        controller.restart();
      case WinDialogAction.menu:
        await Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.menu,
          (_) => false,
        );
    }
  }

  Future<void> _openPauseDialog() async {
    final controller = _controller;
    if (!mounted ||
        controller == null ||
        _isPauseDialogOpen ||
        _isWinDialogOpen) {
      return;
    }

    _isPauseDialogOpen = true;
    final action = await PauseDialog.show(
      context: context,
      levelId: controller.level.id,
      worldKey: controller.level.worldName,
    );
    _isPauseDialogOpen = false;

    if (!mounted || action == null || action == PauseDialogAction.resume) {
      return;
    }

    switch (action) {
      case PauseDialogAction.resume:
        return;
      case PauseDialogAction.restart:
        controller.restart();
      case PauseDialogAction.levelSelect:
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          await Navigator.pushReplacementNamed(context, AppRoutes.levelSelect);
        }
      case PauseDialogAction.menu:
        await Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.menu,
          (_) => false,
        );
    }
  }

  void _handleTileInteracted(Offset normalizedPos) {
    _parallaxOffset.value = normalizedPos * 0.65;
    final controller = _controller;
    final progress = _maybeProgress();
    if (controller != null &&
        progress != null &&
        progress.shouldShowTutorialFor(controller.level.id)) {
      progress.markTutorialSeen(controller.level.id);
    }
  }

  @override
  void dispose() {
    _winDialogTimer?.cancel();
    _parallaxOffset.dispose();
    _controller
      ?..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    final isCompactHeight = MediaQuery.sizeOf(context).height < 680;
    final sectionGap = isCompactHeight ? AppSpacing.xs : AppSpacing.md;

    return ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            unawaited(_openPauseDialog());
          }
        },
        child: Scaffold(
          body: GardenBackground(
            parallaxOffset: _parallaxOffset,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSpacing.maxContentWidth,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: isCompactHeight
                              ? AppSpacing.xs
                              : AppSpacing.sm,
                        ),
                        child: Column(
                          children: [
                            GameplayTopHud(
                              onPause: () => unawaited(_openPauseDialog()),
                            ),
                            SizedBox(height: sectionGap),
                            Expanded(
                              child: PipeBoard(
                                onTileInteracted: _handleTileInteracted,
                                onTileBuild: widget.onTileBuild,
                              ),
                            ),
                            _TutorialSlot(gap: sectionGap),
                            SizedBox(height: sectionGap),
                            const GameplayBottomDock(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                PetalCelebrationOverlay(playTick: _celebrationTick),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TutorialSlot extends StatelessWidget {
  const _TutorialSlot({required this.gap});

  final double gap;

  @override
  Widget build(BuildContext context) {
    ProgressController? progress;
    try {
      progress = context.watch<ProgressController>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }

    final levelId = context.select<GameController, int>((c) => c.level.id);
    if (!progress.shouldShowTutorialFor(levelId)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: TutorialOverlay(
        levelId: levelId,
        onGotIt: () => progress!.markTutorialSeen(levelId),
        onSkipAll: progress.skipAllTutorials,
      ),
    );
  }
}
