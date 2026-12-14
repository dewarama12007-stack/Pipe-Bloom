import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';

/// Describes a lightweight radial water-droplet splash emitted over the board.
class DropletBurstEvent {
  /// Creates a [DropletBurstEvent] at normalized board coordinates
  /// ([fractionalCenter] in `0..1`).
  const DropletBurstEvent({
    required this.tick,
    required this.fractionalCenter,
    this.includePetals = false,
  });

  /// Monotonic counter so consecutive splashes at the same tile replay cleanly.
  final int tick;

  /// Origin inside the board bounds (`0..1` along x and y).
  final Offset fractionalCenter;

  /// Whether to mix blossom-pink sparkles with aqua droplets (on flower bloom).
  final bool includePetals;
}

/// Lightweight droplet splash overlay triggered whenever pipes connect water.
///
/// Isolated inside [IgnorePointer] and [RepaintBoundary] so particles never
/// repaint the pipe grid or intercept rapid tile taps.
class DropletBurstOverlay extends StatefulWidget {
  /// Creates a [DropletBurstOverlay] listening to [burstListenable].
  const DropletBurstOverlay({
    required this.burstListenable,
    super.key,
  });

  /// Emits a new [DropletBurstEvent] whenever water connects on the board.
  final ValueListenable<DropletBurstEvent?> burstListenable;

  @override
  State<DropletBurstOverlay> createState() => _DropletBurstOverlayState();
}

class _DropletBurstOverlayState extends State<DropletBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  DropletBurstEvent? _activeEvent;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    widget.burstListenable.addListener(_onBurst);
  }

  @override
  void didUpdateWidget(DropletBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.burstListenable != widget.burstListenable) {
      oldWidget.burstListenable.removeListener(_onBurst);
      widget.burstListenable.addListener(_onBurst);
    }
  }

  void _onBurst() {
    final event = widget.burstListenable.value;
    if (event == null || !mounted || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _activeEvent = event;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    widget.burstListenable.removeListener(_onBurst);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DropletBurstPainter(
            progress: _controller,
            readEvent: () => _activeEvent,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _DropletBurstPainter extends CustomPainter {
  _DropletBurstPainter({
    required this.progress,
    required this.readEvent,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final DropletBurstEvent? Function() readEvent;

  static const int _count = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final event = readEvent();
    final t = progress.value;
    if (event == null || t <= 0 || t >= 1 || size.isEmpty) {
      return;
    }

    final origin = Offset(
      size.width * event.fractionalCenter.dx,
      size.height * event.fractionalCenter.dy,
    );
    final ease = Curves.easeOutCubic.transform(t);
    final fade = (1 - t).clamp(0.0, 1.0);
    final maxDist = size.shortestSide * 0.16;

    final fillPaint = Paint();
    final glintPaint = Paint()
      ..color = AppColors.pureWhite.withValues(alpha: 0.85 * fade);

    for (var i = 0; i < _count; i++) {
      final angle = (i / _count) * math.pi * 2 + 0.3;
      final speedScale = 0.72 + (i % 3) * 0.2;
      final radius = (2.6 + (i % 3) * 1.1) * (1 - 0.35 * t);
      final dx = math.cos(angle) * maxDist * speedScale * ease;
      final dy = math.sin(angle) * maxDist * speedScale * ease + 14 * t * t;
      final pos = origin.translate(dx, dy);

      final color = event.includePetals && i.isOdd
          ? AppColors.blossomPink
          : (i.isEven ? AppColors.waterAqua : AppColors.waterCore);

      fillPaint.color = color.withValues(alpha: 0.9 * fade);
      canvas.drawCircle(pos, radius, fillPaint);
      canvas.drawCircle(
        pos.translate(-radius * 0.3, -radius * 0.3),
        radius * 0.3,
        glintPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_DropletBurstPainter oldDelegate) => false;
}
