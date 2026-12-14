import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';

/// Branded "Pipe Bloom" logo with a glossy blossom-petal and water-drop emblem.
class PipeBloomLogo extends StatelessWidget {
  /// Creates the [PipeBloomLogo].
  const PipeBloomLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: AppShadows.glassCard,
          ),
          child: SizedBox(
            width: AppSpacing.logoEmblemSize,
            height: AppSpacing.logoEmblemSize,
            child: CustomPaint(
              painter: _LogoEmblemPainter(),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appTitle,
                style: theme.textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(width: AppSpacing.xxs),
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xxs),
                child: Icon(
                  Icons.local_florist_rounded,
                  size: AppSpacing.iconMd,
                  color: AppColors.blossomPink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.menuTagline,
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _LogoEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Frosted circular glass medallion base.
    final medRadius = unit * 0.48;
    canvas.drawCircle(
      center,
      medRadius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [
            AppColors.pureWhite,
            AppColors.mint,
            AppColors.sky,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: medRadius)),
    );
    canvas.drawCircle(
      center,
      medRadius,
      Paint()
        ..color = AppColors.glassBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSpacing.borderMedium,
    );

    // Curved glossy aqua-filled stem pipe entering from bottom-left.
    final pipePath = Path()
      ..moveTo(center.dx - unit * 0.28, center.dy + unit * 0.24)
      ..quadraticBezierTo(
        center.dx - unit * 0.04,
        center.dy + unit * 0.22,
        center.dx,
        center.dy,
      );
    canvas.drawPath(
      pipePath,
      Paint()
        ..color = AppColors.deepTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.16
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      pipePath,
      Paint()
        ..color = AppColors.leafGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.11
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      pipePath,
      Paint()
        ..color = AppColors.waterAqua
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.05
        ..strokeCap = StrokeCap.round,
    );

    // Six glossy pink blossom petals centered slightly upper-right.
    final flowerCenter = center.translate(unit * 0.03, -unit * 0.04);
    const petalCount = 6;
    final petalFill = Paint()..color = AppColors.blossomPink;
    final petalHighlight = Paint()..color = AppColors.blossomPetalLight;
    final petalStroke = Paint()
      ..color = AppColors.deepTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.024;

    for (var i = 0; i < petalCount; i++) {
      final angle = (i * math.pi * 2 / petalCount) - math.pi / 2;
      canvas.save();
      canvas.translate(flowerCenter.dx, flowerCenter.dy);
      canvas.rotate(angle);
      final oval = Rect.fromCenter(
        center: Offset(0, -unit * 0.15),
        width: unit * 0.19,
        height: unit * 0.25,
      );
      canvas.drawOval(oval, petalFill);
      canvas.drawOval(oval.deflate(unit * 0.025), petalHighlight);
      canvas.drawOval(oval, petalStroke);
      canvas.restore();
    }

    // Golden blossom center.
    canvas.drawCircle(
      flowerCenter,
      unit * 0.1,
      Paint()..color = AppColors.deepTeal,
    );
    canvas.drawCircle(
      flowerCenter,
      unit * 0.08,
      Paint()..color = AppColors.blossomCenter,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
