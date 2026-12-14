import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';

/// Soft pastel garden background with translucent leaf silhouettes, slowly
/// floating water droplets, and subtle dual-depth parallax.
///
/// Uses radial alpha-faded leaf washes (zero per-frame `MaskFilter.blur`),
/// isolates painting in a [RepaintBoundary], and updates directly via
/// `CustomPainter(repaint:)` so parent widgets never rebuild per frame.
class GardenBackground extends StatefulWidget {
  /// Creates a [GardenBackground] behind [child].
  const GardenBackground({
    required this.child,
    super.key,
    this.animate = true,
    this.parallaxOffset,
  });

  /// Foreground content layered over the garden scene.
  final Widget child;

  /// Whether ambient leaf sway and floating droplets animate.
  final bool animate;

  /// Optional normalized parallax offset (`dx`, `dy` in `-1..1`) driving subtle
  /// foreground/background depth shift without rebuilding widgets.
  final ValueListenable<Offset>? parallaxOffset;

  @override
  State<GardenBackground> createState() => _GardenBackgroundState();
}

class _GardenBackgroundState extends State<GardenBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Listenable _repaintListenable;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.backgroundLoopDuration,
    );
    _rebuildListenable();
  }

  void _rebuildListenable() {
    final parallax = widget.parallaxOffset;
    _repaintListenable = parallax == null
        ? _controller
        : Listenable.merge([_controller, parallax]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(GardenBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parallaxOffset != widget.parallaxOffset) {
      _rebuildListenable();
    }
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final shouldAnimate =
        widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.mint,
                AppColors.sky,
                AppColors.lavender,
              ],
            ),
          ),
        ),
        RepaintBoundary(
          child: CustomPaint(
            painter: _GardenAmbientPainter(
              repaint: _repaintListenable,
              progress: _controller,
              parallaxOffset: widget.parallaxOffset,
            ),
            isComplex: true,
            willChange: widget.animate,
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _LeafSpec {
  const _LeafSpec({
    required this.xFrac,
    required this.yFrac,
    required this.length,
    required this.width,
    required this.baseAngle,
    required this.phase,
    required this.color,
  });

  final double xFrac;
  final double yFrac;
  final double length;
  final double width;
  final double baseAngle;
  final double phase;
  final Color color;
}

class _DropletSpec {
  const _DropletSpec({
    required this.xFrac,
    required this.yStart,
    required this.radius,
    required this.drift,
    required this.phase,
  });

  final double xFrac;
  final double yStart;
  final double radius;
  final double drift;
  final double phase;
}

class _GardenAmbientPainter extends CustomPainter {
  _GardenAmbientPainter({
    required super.repaint,
    required this.progress,
    required this.parallaxOffset,
  });

  final Animation<double> progress;
  final ValueListenable<Offset>? parallaxOffset;

  static const double _leafParallaxPx = 10;
  static const double _dropletParallaxPx = 18;

  static const List<_LeafSpec> _leaves = [
    _LeafSpec(
      xFrac: 0.08,
      yFrac: 0.14,
      length: 190,
      width: 92,
      baseAngle: 0.55,
      phase: 0,
      color: AppColors.gardenLeafGreen,
    ),
    _LeafSpec(
      xFrac: 0.92,
      yFrac: 0.22,
      length: 210,
      width: 98,
      baseAngle: 2.4,
      phase: 1.4,
      color: AppColors.gardenLeafAqua,
    ),
    _LeafSpec(
      xFrac: 0.14,
      yFrac: 0.78,
      length: 200,
      width: 94,
      baseAngle: -0.65,
      phase: 2.8,
      color: AppColors.gardenLeafBlossom,
    ),
    _LeafSpec(
      xFrac: 0.88,
      yFrac: 0.84,
      length: 220,
      width: 102,
      baseAngle: -2.45,
      phase: 4.1,
      color: AppColors.gardenLeafGreen,
    ),
    _LeafSpec(
      xFrac: 0.52,
      yFrac: 0.5,
      length: 170,
      width: 82,
      baseAngle: 0.9,
      phase: 5.2,
      color: AppColors.gardenLeafAqua,
    ),
  ];

  static const List<_DropletSpec> _droplets = [
    _DropletSpec(xFrac: 0.12, yStart: 0.18, radius: 7, drift: 14, phase: 0),
    _DropletSpec(xFrac: 0.27, yStart: 0.62, radius: 5, drift: 10, phase: 1.1),
    _DropletSpec(xFrac: 0.41, yStart: 0.35, radius: 9, drift: 16, phase: 2.3),
    _DropletSpec(xFrac: 0.58, yStart: 0.82, radius: 6, drift: 12, phase: 3.4),
    _DropletSpec(xFrac: 0.73, yStart: 0.28, radius: 8, drift: 15, phase: 4.2),
    _DropletSpec(xFrac: 0.86, yStart: 0.68, radius: 5, drift: 11, phase: 5.1),
    _DropletSpec(xFrac: 0.2, yStart: 0.9, radius: 6, drift: 13, phase: 0.7),
    _DropletSpec(xFrac: 0.65, yStart: 0.1, radius: 7, drift: 12, phase: 2.9),
    _DropletSpec(xFrac: 0.48, yStart: 0.55, radius: 4, drift: 9, phase: 4.8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final t = progress.value;
    final cycle = t * math.pi * 2;
    final p = parallaxOffset?.value ?? Offset.zero;
    final leafPx = Offset(p.dx * _leafParallaxPx, p.dy * _leafParallaxPx);
    final dropPx = Offset(p.dx * _dropletParallaxPx, p.dy * _dropletParallaxPx);

    // 1. Soft radial-faded leaf silhouettes (zero MaskFilter.blur cost).
    final leafPaint = Paint();
    for (final leaf in _leaves) {
      final sway = math.sin(cycle + leaf.phase) * 0.08;
      final dy = math.cos(cycle + leaf.phase) * 8;
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: leaf.length,
        height: leaf.width,
      );
      leafPaint.shader = RadialGradient(
        colors: [
          leaf.color,
          leaf.color.withValues(alpha: leaf.color.a * 0.45),
          AppColors.transparent,
        ],
        stops: const [0, 0.58, 1],
      ).createShader(rect);

      canvas.save();
      canvas.translate(
        size.width * leaf.xFrac + leafPx.dx,
        size.height * leaf.yFrac + dy + leafPx.dy,
      );
      canvas.rotate(leaf.baseAngle + sway);
      canvas.drawOval(rect, leafPaint);
      canvas.restore();
    }

    // 2. Gently floating translucent water droplets at foreground parallax depth.
    final dropletPaint = Paint()..color = AppColors.dropletFill;
    final glintPaint = Paint()..color = AppColors.dropletHighlight;

    for (final droplet in _droplets) {
      final wrappedY = (droplet.yStart - t) % 1.0;
      final yPos =
          (wrappedY < 0 ? wrappedY + 1.0 : wrappedY) * size.height + dropPx.dy;
      final xPos =
          size.width * droplet.xFrac +
          math.sin(cycle + droplet.phase) * droplet.drift +
          dropPx.dx;
      final center = Offset(xPos, yPos);

      canvas.drawCircle(center, droplet.radius, dropletPaint);
      canvas.drawCircle(
        center.translate(-droplet.radius * 0.3, -droplet.radius * 0.3),
        droplet.radius * 0.28,
        glintPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_GardenAmbientPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.parallaxOffset != parallaxOffset;
  }
}
