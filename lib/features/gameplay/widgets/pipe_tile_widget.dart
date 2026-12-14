import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/gameplay/controller/tile_render_state.dart';
import 'package:pipe_bloom/features/gameplay/painters/pipe_tile_painter.dart';
import 'package:pipe_bloom/features/gameplay/widgets/tile_slot_chrome.dart';
import 'package:pipe_bloom/game/game.dart';

/// Interactive single tile on the Pipe Bloom board.
///
/// Subscribes directly to its own [ValueListenable] so only tiles affected by
/// a move rebuild. Drives smooth 180ms clockwise rotation (`easeOutBack`),
/// staggered water fill, flower petal bloom, and locked-tile shake feedback.
class PipeTileWidget extends StatefulWidget {
  /// Creates a [PipeTileWidget].
  const PipeTileWidget({
    required this.tileListenable,
    required this.onTap,
    super.key,
    this.onTileBuild,
  });

  /// Per-cell reactive render state.
  final ValueListenable<TileRenderState> tileListenable;

  /// Callback invoked when this tile is tapped.
  final VoidCallback onTap;

  /// Optional test hook invoked whenever this tile rebuilds from its notifier.
  @visibleForTesting
  final VoidCallback? onTileBuild;

  @override
  State<PipeTileWidget> createState() => _PipeTileWidgetState();
}

class _PipeTileWidgetState extends State<PipeTileWidget>
    with TickerProviderStateMixin {
  late final AnimationController _waterController;
  late final AnimationController _bloomController;
  late final AnimationController _shakeController;
  late final Listenable _tileAnimations;

  late CurvedAnimation _waterAnim;
  late CurvedAnimation _bloomAnim;

  late TileRenderState _lastState;

  @override
  void initState() {
    super.initState();
    _lastState = widget.tileListenable.value;

    _waterController = AnimationController(
      vsync: this,
      duration: AppSpacing.waterFillDuration,
      value: _lastState.isFilled ? 1 : 0,
    );
    _waterAnim = CurvedAnimation(
      parent: _waterController,
      curve: Curves.easeOutCubic,
    );

    _bloomController = AnimationController(
      vsync: this,
      duration: AppSpacing.flowerBloomDuration,
      value: _lastState.isBloomed ? 1 : 0,
    );
    _bloomAnim = CurvedAnimation(
      parent: _bloomController,
      curve: Curves.easeOutBack,
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: AppSpacing.lockedShakeDuration,
    );
    _tileAnimations = Listenable.merge([_waterController, _bloomController]);

    widget.tileListenable.addListener(_onStateChanged);
  }

  @override
  void didUpdateWidget(PipeTileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tileListenable != widget.tileListenable) {
      oldWidget.tileListenable.removeListener(_onStateChanged);
      _lastState = widget.tileListenable.value;
      _waterController.value = _lastState.isFilled ? 1 : 0;
      _bloomController.value = _lastState.isBloomed ? 1 : 0;
      _shakeController.value = 0;
      widget.tileListenable.addListener(_onStateChanged);
    }
  }

  void _onStateChanged() {
    final next = widget.tileListenable.value;
    final prev = _lastState;
    _lastState = next;

    final reduceMotion = mounted && MediaQuery.disableAnimationsOf(context);

    // 1. Staggered water fill / smooth drain.
    if (next.isFilled != prev.isFilled) {
      _waterAnim.dispose();
      if (reduceMotion) {
        _waterAnim = CurvedAnimation(
          parent: _waterController,
          curve: Curves.linear,
        );
        _waterController.value = next.isFilled ? 1 : 0;
      } else if (next.isFilled) {
        final delayMs = next.flowDelayMs;
        final fillMs = AppSpacing.waterFillDuration.inMilliseconds;
        final totalMs = delayMs + fillMs;
        _waterController.duration = Duration(milliseconds: totalMs);
        final startFraction = delayMs / totalMs;
        _waterAnim = CurvedAnimation(
          parent: _waterController,
          curve: Interval(startFraction, 1, curve: Curves.easeOutCubic),
        );
        _waterController.forward(from: 0);
      } else {
        _waterController.duration = AppSpacing.waterFillDuration;
        _waterAnim = CurvedAnimation(
          parent: _waterController,
          curve: Curves.easeOutCubic,
        );
        _waterController.reverse();
      }
    }

    // 2. Flower bloom scale + petal unfurl synced to water wave arrival.
    if (next.isBloomed != prev.isBloomed) {
      _bloomAnim.dispose();
      if (reduceMotion) {
        _bloomAnim = CurvedAnimation(
          parent: _bloomController,
          curve: Curves.linear,
        );
        _bloomController.value = next.isBloomed ? 1 : 0;
      } else if (next.isBloomed) {
        final delayMs = next.flowDelayMs;
        final bloomMs = AppSpacing.flowerBloomDuration.inMilliseconds;
        final totalMs = delayMs + bloomMs;
        _bloomController.duration = Duration(milliseconds: totalMs);
        final startFraction = delayMs / totalMs;
        _bloomAnim = CurvedAnimation(
          parent: _bloomController,
          curve: Interval(startFraction, 1, curve: Curves.easeOutBack),
        );
        _bloomController.forward(from: 0);
      } else {
        _bloomController.duration = AppSpacing.waterFillDuration;
        _bloomAnim = CurvedAnimation(
          parent: _bloomController,
          curve: Curves.easeOutCubic,
        );
        _bloomController.reverse();
      }
    }

    // 3. Locked tile tap shake feedback.
    if (next.lockedTapTick != prev.lockedTapTick && !reduceMotion) {
      _shakeController.forward(from: 0);
    }
  }

  void _handleTap(TileRenderState state) {
    if (state.tile.type == PipeType.empty) {
      return;
    }
    widget.onTap();
  }

  @override
  void dispose() {
    widget.tileListenable.removeListener(_onStateChanged);
    _waterAnim.dispose();
    _bloomAnim.dispose();
    _waterController.dispose();
    _bloomController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ValueListenableBuilder<TileRenderState>(
      valueListenable: widget.tileListenable,
      builder: (context, state, _) {
        widget.onTileBuild?.call();
        final tile = state.tile;
        final showLockBadge =
            tile.isLocked &&
            tile.type != PipeType.source &&
            tile.type != PipeType.flower;

        return Semantics(
          button: tile.type != PipeType.empty,
          label: l10n.tileSemanticLabel(
            type: tile.type,
            row: tile.row,
            col: tile.col,
            isLocked: tile.isLocked,
            isFilled: state.isFilled,
            isBloomed: state.isBloomed,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _handleTap(state),
            child: AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final t = _shakeController.value;
                final shakeOffset = t == 0
                    ? 0.0
                    : math.sin(t * math.pi * 4) * (1 - t) * AppSpacing.xs;
                return Transform.translate(
                  offset: Offset(shakeOffset, 0),
                  child: child,
                );
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TileSlotBackdrop(
                    isLocked: showLockBadge,
                    isHinted: state.isHinted,
                    isFilled: state.isFilled,
                  ),
                  AnimatedRotation(
                    turns: state.visualTurns * 0.25,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppSpacing.tileRotateDuration,
                    curve: Curves.easeOutBack,
                    child: AnimatedBuilder(
                      animation: _tileAnimations,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: PipeTilePainter(
                            type: tile.type,
                            waterProgress: _waterAnim.value,
                            bloomProgress: _bloomAnim.value,
                          ),
                          child: const SizedBox.expand(),
                        );
                      },
                    ),
                  ),
                  if (showLockBadge)
                    const Positioned(
                      right: AppSpacing.xxs,
                      bottom: AppSpacing.xxs,
                      child: LockPinBadge(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
