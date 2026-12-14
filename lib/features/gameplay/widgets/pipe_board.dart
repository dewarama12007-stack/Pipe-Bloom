import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';
import 'package:pipe_bloom/features/gameplay/controller/game_controller.dart';
import 'package:pipe_bloom/features/gameplay/painters/droplet_burst_overlay.dart';
import 'package:pipe_bloom/features/gameplay/widgets/pipe_tile_widget.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:provider/provider.dart';

/// Responsive puzzle board rendered inside a single large blurred [GlassCard]
/// tray with droplet splash particles when pipes connect water.
///
/// Subscribes only to `(levelId, rows, cols)` so tapping a tile never rebuilds
/// the whole board.
class PipeBoard extends StatefulWidget {
  /// Creates a [PipeBoard].
  const PipeBoard({
    super.key,
    this.onTileInteracted,
    this.onTileBuild,
  });

  /// Invoked with normalized coordinates (`-1..1`) whenever a rotatable tile is
  /// tapped (used for subtle background parallax and tutorial auto-dismiss).
  final ValueChanged<Offset>? onTileInteracted;

  /// Optional test callback invoked whenever a specific tile `(row, col)` rebuilds.
  @visibleForTesting
  final void Function(int row, int col)? onTileBuild;

  @override
  State<PipeBoard> createState() => _PipeBoardState();
}

class _PipeBoardState extends State<PipeBoard> {
  final ValueNotifier<DropletBurstEvent?> _dropletBurst = ValueNotifier(null);
  int _burstTick = 0;

  @override
  void dispose() {
    _dropletBurst.dispose();
    super.dispose();
  }

  void _handleTileTap(
    BuildContext context,
    GameController controller,
    int row,
    int col,
    int rows,
    int cols,
  ) {
    final outcome = controller.rotateTile(row, col);
    final audio = AudioService.maybeOf(context);

    if (outcome != TileTapOutcome.ignored && outcome != TileTapOutcome.locked) {
      final normX = ((col + 0.5) / cols) * 2 - 1;
      final normY = ((row + 0.5) / rows) * 2 - 1;
      widget.onTileInteracted?.call(Offset(normX, normY));
    }

    switch (outcome) {
      case TileTapOutcome.ignored:
        return;
      case TileTapOutcome.locked:
        AppHaptics.medium(context);
        if (audio != null) {
          unawaited(audio.playSfx(SoundEffect.locked));
        }
      case TileTapOutcome.rotated:
        AppHaptics.selection(context);
        if (audio != null) {
          unawaited(audio.playSfx(SoundEffect.rotate));
        }
      case TileTapOutcome.waterConnected:
        AppHaptics.selection(context);
        _emitBurst(row: row, col: col, rows: rows, cols: cols);
        if (audio != null) {
          unawaited(audio.playWaterConnected());
        }
      case TileTapOutcome.flowerBloomed:
        AppHaptics.light(context);
        _emitBurst(
          row: row,
          col: col,
          rows: rows,
          cols: cols,
          includePetals: true,
        );
        if (audio != null) {
          unawaited(audio.playFlowerBloomed());
        }
      case TileTapOutcome.levelWon:
        AppHaptics.heavy(context);
        _emitBurst(
          row: row,
          col: col,
          rows: rows,
          cols: cols,
          includePetals: true,
        );
        if (audio != null) {
          unawaited(audio.playLevelWon());
        }
    }
  }

  void _emitBurst({
    required int row,
    required int col,
    required int rows,
    required int cols,
    bool includePetals = false,
  }) {
    _burstTick++;
    _dropletBurst.value = DropletBurstEvent(
      tick: _burstTick,
      fractionalCenter: Offset((col + 0.5) / cols, (row + 0.5) / rows),
      includePetals: includePetals,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<GameController, (int, int, int)>(
      selector: (_, controller) => (
        controller.level.id,
        controller.board.rows,
        controller.board.cols,
      ),
      builder: (context, layout, _) {
        final (levelId, rows, cols) = layout;
        final controller = context.read<GameController>();

        return Center(
          child: AspectRatio(
            aspectRatio: cols / rows,
            child: GlassCard(
              opacity: 0.22,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: Column(
                      children: [
                        for (var r = 0; r < rows; r++)
                          Expanded(
                            child: Row(
                              children: [
                                for (var c = 0; c < cols; c++)
                                  Expanded(
                                    child: PipeTileWidget(
                                      key: ValueKey(
                                        'tile_${levelId}_${r}_$c',
                                      ),
                                      tileListenable:
                                          controller.tileListenable(r, c),
                                      onTap: () => _handleTileTap(
                                        context,
                                        controller,
                                        r,
                                        c,
                                        rows,
                                        cols,
                                      ),
                                      onTileBuild: widget.onTileBuild == null
                                          ? null
                                          : () => widget.onTileBuild!(r, c),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  DropletBurstOverlay(burstListenable: _dropletBurst),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
