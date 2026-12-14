import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';

/// Lightweight bursting blossom petal celebration overlay triggered on win.
///
/// Isolated inside a [RepaintBoundary] and [IgnorePointer] so it adds zero
/// layout cost and never intercepts touch events.
class PetalCelebrationOverlay extends StatefulWidget {
  /// Creates a [PetalCelebrationOverlay] that plays whenever [playTick]
  /// increments above zero.
  const PetalCelebrationOverlay({
    required this.playTick,
    super.key,
  });

  /// Monotonic win counter; incrementing starts a fresh petal burst.
  final int playTick;

  @override
  State<PetalCelebrationOverlay> createState() =>
      _PetalCelebrationOverlayState();
}

class _PetalCelebrationOverlayState extends State<PetalCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.celebrationDuration,
    );
    if (widget.playTick > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(PetalCelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playTick > oldWidget.playTick) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.playTick == 0 || MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PetalBurstPainter(progress: _controller),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PetalParticle {
  const _PetalParticle({
    required this.angle,
    required this.speed,
    required this.spin,
    required this.size,
    required this.swayPhase,
    required this.color,
  });

  final double angle;
  final double speed;
  final double spin;
  final double size;
  final double swayPhase;
  final Color color;
}

class _PetalBurstPainter extends CustomPainter {
  _PetalBurstPainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;

  static final List<_PetalParticle> _particles = List.unmodifiable(
    List.generate(26, (i) {
      const palette = [
        AppColors.blossomPink,
        AppColors.blossomPetalLight,
        AppColors.waterAqua,
        AppColors.leafGreen,
        AppColors.brass,
      ];
      final spread = (i / 26) * math.pi * 2;
      return _PetalParticle(
        angle: spread,
        speed: 130 + (i % 5) * 42,
        spin: (i.isEven ? 1 : -1) * (2.5 + (i % 4) * 0.9),
        size: 10 + (i % 4) * 3.5,
        swayPhase: i * 0.7,
        color: palette[i % palette.length],
      );
    }),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1 || size.isEmpty) {
      return;
    }

    final origin = Offset(size.width * 0.5, size.height * 0.45);
    final fade = t < 0.7 ? 1.0 : ((1.0 - t) / 0.3).clamp(0.0, 1.0);
    final ease = Curves.easeOutCubic.transform(t);
    final gravity = 260 * t * t;

    final paint = Paint();

    for (final p in _particles) {
      final dx =
          math.cos(p.angle) * p.speed * ease +
          math.sin(t * 7 + p.swayPhase) * 18 * t;
      final dy = math.sin(p.angle) * p.speed * ease + gravity;
      final pos = origin.translate(dx, dy);

      paint.color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.angle + p.spin * t);
      final oval = Rect.fromCenter(
        center: Offset.zero,
        width: p.size * 1.4,
        height: p.size * 0.85,
      );
      canvas.drawOval(oval, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalBurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
