import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/features/gameplay/painters/pipe_decor_painter.dart';
import 'package:pipe_bloom/game/game.dart';

/// Paints solid, glossy ceramic-and-brass pipes, glowing aqua water streams,
/// brass water sources, and blooming flowers at canonical `rotation == 0`.
///
/// The parent widget applies smooth clockwise rotation via `AnimatedRotation`.
class PipeTilePainter extends CustomPainter {
  /// Creates a [PipeTilePainter].
  const PipeTilePainter({
    required this.type,
    required this.waterProgress,
    required this.bloomProgress,
  });

  /// Pipe shape to draw in canonical `rotation == 0` orientation.
  final PipeType type;

  /// Animated water fill progress (`0.0` = dry, `1.0` = fully glowing aqua).
  final double waterProgress;

  /// Animated flower petal-opening progress (`0.0` = closed bud, `1.0` = full bloom).
  final double bloomProgress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    switch (type) {
      case PipeType.empty:
        _paintEmpty(canvas, size);
      case PipeType.straight:
        _paintPipePaths(canvas, size, [_straightPath(size)], const [
          Direction.up,
          Direction.down,
        ]);
      case PipeType.elbow:
        _paintPipePaths(canvas, size, [_elbowPath(size)], const [
          Direction.up,
          Direction.right,
        ]);
      case PipeType.tee:
        _paintPipePaths(
          canvas,
          size,
          [_straightPath(size), _armPath(size, Direction.right)],
          const [Direction.up, Direction.right, Direction.down],
          drawHub: true,
        );
      case PipeType.cross:
        _paintPipePaths(
          canvas,
          size,
          [_straightPath(size), _horizontalPath(size)],
          const [Direction.up, Direction.right, Direction.down, Direction.left],
          drawHub: true,
        );
      case PipeType.source:
        _paintPipePaths(canvas, size, [_armPath(size, Direction.up)], const [
          Direction.up,
        ]);
        paintBrassSourceValve(canvas, size);
      case PipeType.flower:
        paintFlowerTile(
          canvas: canvas,
          size: size,
          stemPath: _armPath(size, Direction.up),
          waterProgress: waterProgress,
          bloomProgress: bloomProgress,
          drawTopCollar: () => paintPipeBrassCollar(canvas, size, Direction.up),
        );
    }
  }

  void _paintEmpty(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    canvas.drawCircle(
      center,
      size.shortestSide * 0.06,
      Paint()..color = AppColors.emptyTileAccent,
    );
  }

  void _paintPipePaths(
    Canvas canvas,
    Size size,
    List<Path> paths,
    List<Direction> ports, {
    bool drawHub = false,
  }) {
    final unit = size.shortestSide;
    final pipeWidth = unit * 0.34;
    final outlineWidth = pipeWidth + unit * 0.08;
    final rect = Offset.zero & size;

    final outlinePaint = Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = outlineWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.pipeCeramicLight,
          AppColors.pipeCeramicMid,
          AppColors.pipeCeramicShadow,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = pipeWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;

    final sheenPaint = Paint()
      ..color = AppColors.pureWhite.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = pipeWidth * 0.22
      ..strokeCap = StrokeCap.round;

    for (final path in paths) {
      canvas.drawPath(path, outlinePaint);
    }
    for (final path in paths) {
      canvas.drawPath(path, bodyPaint);
      canvas.drawPath(path, sheenPaint);
    }

    if (drawHub) {
      paintPipeCenterHub(canvas, size, unit * 0.25);
    }

    final water = waterProgress.clamp(0.0, 1.0);
    if (water > 0.01) {
      _paintWaterStream(canvas, size, paths, water, drawHub: drawHub);
    }

    for (final dir in ports) {
      paintPipeBrassCollar(canvas, size, dir);
    }
  }

  void _paintWaterStream(
    Canvas canvas,
    Size size,
    List<Path> paths,
    double water, {
    bool drawHub = false,
  }) {
    final unit = size.shortestSide;
    final waterWidth = unit * 0.18 * (0.45 + 0.55 * water);
    final rect = Offset.zero & size;

    // Lightweight translucent outer aqua halo (avoids per-tile MaskFilter.blur).
    final haloPaint = Paint()
      ..color = AppColors.waterGlow.withValues(alpha: 0.38 * water)
      ..style = PaintingStyle.stroke
      ..strokeWidth = waterWidth * 1.7
      ..strokeCap = StrokeCap.round;

    final streamPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.waterCore,
          AppColors.waterAqua,
          AppColors.waterDeep,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = waterWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;

    // High-contrast non-color flow beads along the stream center for
    // colorblind accessibility (distinct pattern vs dry ceramic pipes).
    final beadPaint = Paint()
      ..color = AppColors.pureWhite.withValues(alpha: 0.92 * water);
    final beadRimPaint = Paint()
      ..color = AppColors.deepTeal.withValues(alpha: 0.45 * water)
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.015;

    for (final path in paths) {
      canvas.drawPath(path, haloPaint);
      canvas.drawPath(path, streamPaint);
      _paintFlowBeads(canvas, path, unit, beadPaint, beadRimPaint);
    }

    if (drawHub) {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      canvas.drawCircle(
        center,
        unit * 0.145 * water,
        Paint()..color = AppColors.waterAqua,
      );
      canvas.drawCircle(
        center,
        unit * 0.055 * water,
        beadPaint,
      );
    }
  }

  void _paintFlowBeads(
    Canvas canvas,
    Path path,
    double unit,
    Paint fill,
    Paint rim,
  ) {
    final step = unit * 0.24;
    final beadRadius = unit * 0.038;
    for (final metric in path.computeMetrics()) {
      for (var d = step * 0.5; d < metric.length - step * 0.25; d += step) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent == null) {
          continue;
        }
        canvas.drawCircle(tangent.position, beadRadius, fill);
        canvas.drawCircle(tangent.position, beadRadius, rim);
      }
    }
  }

  static Path _straightPath(Size size) {
    final cx = size.width * 0.5;
    return Path()
      ..moveTo(cx, 0)
      ..lineTo(cx, size.height);
  }

  static Path _horizontalPath(Size size) {
    final cy = size.height * 0.5;
    return Path()
      ..moveTo(0, cy)
      ..lineTo(size.width, cy);
  }

  static Path _elbowPath(Size size) {
    final r = size.width * 0.5;
    final arcRect = Rect.fromCircle(center: Offset(size.width, 0), radius: r);
    return Path()..addArc(arcRect, math.pi, -math.pi * 0.5);
  }

  static Path _armPath(Size size, Direction dir) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final end = switch (dir) {
      Direction.up => Offset(cx, 0),
      Direction.right => Offset(size.width, cy),
      Direction.down => Offset(cx, size.height),
      Direction.left => Offset(0, cy),
    };
    return Path()
      ..moveTo(cx, cy)
      ..lineTo(end.dx, end.dy);
  }

  @override
  bool shouldRepaint(PipeTilePainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.waterProgress != waterProgress ||
        oldDelegate.bloomProgress != bloomProgress;
  }
}
