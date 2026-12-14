import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/game/game.dart';

/// Paints a rounded brass-trimmed junction hub centered on [size].
void paintPipeCenterHub(Canvas canvas, Size size, double radius) {
  final center = Offset(size.width * 0.5, size.height * 0.5);
  final rect = Rect.fromCircle(center: center, radius: radius);

  canvas.drawCircle(
    center,
    radius + size.shortestSide * 0.035,
    Paint()..color = AppColors.deepTeal,
  );
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.35),
        colors: [
          AppColors.pipeBrassLight,
          AppColors.brass,
          AppColors.pipeBrassDark,
        ],
      ).createShader(rect),
  );
  canvas.drawCircle(
    center,
    radius * 0.68,
    Paint()..color = AppColors.pipeCeramicMid,
  );
}

/// Paints a polished brass port collar along edge [dir] of [size].
void paintPipeBrassCollar(Canvas canvas, Size size, Direction dir) {
  final unit = size.shortestSide;
  final length = unit * 0.42;
  final thickness = unit * 0.11;
  final halfL = length * 0.5;
  final inset = unit * 0.015;

  final rect = switch (dir) {
    Direction.up => Rect.fromLTWH(
      size.width * 0.5 - halfL,
      inset,
      length,
      thickness,
    ),
    Direction.down => Rect.fromLTWH(
      size.width * 0.5 - halfL,
      size.height - thickness - inset,
      length,
      thickness,
    ),
    Direction.left => Rect.fromLTWH(
      inset,
      size.height * 0.5 - halfL,
      thickness,
      length,
    ),
    Direction.right => Rect.fromLTWH(
      size.width - thickness - inset,
      size.height * 0.5 - halfL,
      thickness,
      length,
    ),
  };

  final rrect = RRect.fromRectAndRadius(
    rect,
    Radius.circular(thickness * 0.45),
  );
  canvas.drawRRect(
    rrect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.pipeBrassLight,
          AppColors.brass,
          AppColors.pipeBrassDark,
        ],
      ).createShader(rect),
  );
  canvas.drawRRect(
    rrect,
    Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.025,
  );
}

/// Paints the polished brass source fountain valve centered on [size].
void paintBrassSourceValve(Canvas canvas, Size size) {
  final unit = size.shortestSide;
  final center = Offset(size.width * 0.5, size.height * 0.5);
  final outerRadius = unit * 0.34;
  final valveRect = Rect.fromCircle(center: center, radius: outerRadius);

  canvas.drawCircle(
    center,
    outerRadius + unit * 0.04,
    Paint()..color = AppColors.deepTeal,
  );
  canvas.drawCircle(
    center,
    outerRadius,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.35),
        colors: [
          AppColors.pipeBrassLight,
          AppColors.brass,
          AppColors.pipeBrassDark,
        ],
      ).createShader(valveRect),
  );

  // Glowing aqua spring core at valve center (radial gradient halo, zero blur filter).
  final coreRadius = unit * 0.19;
  final haloRadius = coreRadius * 1.45;
  canvas.drawCircle(
    center,
    haloRadius,
    Paint()
      ..shader = const RadialGradient(
        colors: [AppColors.waterGlow, AppColors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
  );
  canvas.drawCircle(
    center,
    coreRadius,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.3),
        colors: [
          AppColors.waterCore,
          AppColors.waterAqua,
          AppColors.waterDeep,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius)),
  );
  canvas.drawCircle(
    center.translate(-coreRadius * 0.32, -coreRadius * 0.32),
    coreRadius * 0.28,
    Paint()..color = AppColors.pureWhite.withValues(alpha: 0.85),
  );
}

/// Paints a flower bud / blooming blossom with stem, leaves, and animated
/// petal opening (`bloomProgress` in `0.0..1.2`).
void paintFlowerTile({
  required Canvas canvas,
  required Size size,
  required Path stemPath,
  required double waterProgress,
  required double bloomProgress,
  required void Function() drawTopCollar,
}) {
  final unit = size.shortestSide;
  final center = Offset(size.width * 0.5, size.height * 0.5);
  final water = waterProgress.clamp(0.0, 1.0);
  final bloom = bloomProgress.clamp(0.0, 1.3);

  // Botanical stem leading from top port to blossom center.
  canvas.drawPath(
    stemPath,
    Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.24
      ..strokeCap = StrokeCap.round,
  );
  canvas.drawPath(
    stemPath,
    Paint()
      ..color = water > 0.1 ? AppColors.leafGreen : AppColors.leafGreenDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.17
      ..strokeCap = StrokeCap.round,
  );
  if (water > 0.01) {
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = AppColors.waterAqua.withValues(alpha: 0.85 * water)
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.075
        ..strokeCap = StrokeCap.round,
    );
  }
  drawTopCollar();

  // Scale only the blossom head (leaves, halo, petals, core) during bloom so
  // the stem and brass collar stay anchored flush with neighboring pipes.
  final headScale = 0.90 + 0.10 * bloom.clamp(0.0, 1.12);
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(headScale);
  canvas.translate(-center.dx, -center.dy);

  _paintLeaf(canvas, center.translate(-unit * 0.14, -unit * 0.14), unit, -0.7);
  _paintLeaf(canvas, center.translate(unit * 0.14, -unit * 0.14), unit, 0.7);

  if (bloom > 0.05) {
    final haloRadius = unit * 0.42 * bloom.clamp(0.0, 1.0);
    final glowAlpha = 0.34 * bloom.clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.blossomPink.withValues(alpha: glowAlpha),
            AppColors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );
  }

  // Six petals open radially outward as bloomProgress rises from 0 -> 1.
  const petalCount = 6;
  final openFactor = bloom.clamp(0.0, 1.15);
  final petalOffset = unit * (0.04 + 0.16 * openFactor);
  final petalRadiusX = unit * (0.09 + 0.065 * openFactor);
  final petalRadiusY = unit * (0.11 + 0.08 * openFactor);

  final petalFill = Paint()
    ..color = Color.lerp(
      AppColors.blossomBud,
      AppColors.blossomPink,
      openFactor.clamp(0.0, 1.0),
    )!;
  final petalHighlight = Paint()
    ..color = AppColors.blossomPetalLight.withValues(
      alpha: 0.4 + 0.45 * openFactor.clamp(0.0, 1.0),
    );
  final petalOutline = Paint()
    ..color = AppColors.deepTeal
    ..style = PaintingStyle.stroke
    ..strokeWidth = unit * 0.028;

  for (var i = 0; i < petalCount; i++) {
    final angle = (i * math.pi * 2 / petalCount) - math.pi / 2;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final oval = Rect.fromCenter(
      center: Offset(0, -petalOffset),
      width: petalRadiusX * 2,
      height: petalRadiusY * 2,
    );
    canvas.drawOval(oval, petalFill);
    canvas.drawOval(oval.deflate(unit * 0.03), petalHighlight);
    canvas.drawOval(oval, petalOutline);
    canvas.restore();
  }

  // Warm golden pollen center appears brightly when bloomed.
  final coreRadius = unit * (0.075 + 0.055 * openFactor.clamp(0.0, 1.0));
  canvas.drawCircle(
    center,
    coreRadius + unit * 0.02,
    Paint()..color = AppColors.deepTeal,
  );
  canvas.drawCircle(
    center,
    coreRadius,
    Paint()
      ..color = Color.lerp(
        AppColors.leafGreen,
        AppColors.blossomCenter,
        openFactor.clamp(0.0, 1.0),
      )!,
  );
  canvas.restore();
}

void _paintLeaf(Canvas canvas, Offset origin, double unit, double angle) {
  canvas.save();
  canvas.translate(origin.dx, origin.dy);
  canvas.rotate(angle);
  final path = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-unit * 0.12, -unit * 0.08, 0, -unit * 0.18)
    ..quadraticBezierTo(unit * 0.12, -unit * 0.08, 0, 0)
    ..close();
  canvas.drawPath(path, Paint()..color = AppColors.leafGreen);
  canvas.drawPath(
    path,
    Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.022,
  );
  canvas.restore();
}
