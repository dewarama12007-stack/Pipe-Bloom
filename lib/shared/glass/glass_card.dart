import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';

/// Liquid Glass panel container with backdrop blur, translucent white fill
/// (`0.12`–`0.25` opacity), 1px luminous edge, soft inner glow, and top sheen.
///
/// Use [GlassCard] for large containers only; avoid nesting blurred cards to
/// preserve GPU frame budgets.
class GlassCard extends StatelessWidget {
  /// Creates a [GlassCard] wrapping [child].
  const GlassCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.borderRadius = AppSpacing.radiusPanel,
    this.opacity = 0.20,
    this.enableBlur = true,
    this.shadows = AppShadows.glassCard,
    this.tintColor,
  }) : assert(
         opacity >= 0.12 && opacity <= 0.25,
         'GlassCard opacity should stay within the 0.12..0.25 Liquid Glass range.',
       );

  /// Content displayed inside the glass panel.
  final Widget child;

  /// Inner padding around [child].
  final EdgeInsetsGeometry padding;

  /// Corner radius of the panel (defaults to `AppSpacing.radiusPanel` = 28).
  final double borderRadius;

  /// Translucent white fill opacity in `0.12..0.25`.
  final double opacity;

  /// Whether to apply a `BackdropFilter` blur pass behind this container.
  final bool enableBlur;

  /// Drop shadows rendered behind the panel.
  final List<BoxShadow> shadows;

  /// Optional subtle tint layered over the white glass base.
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final topAlpha = (opacity + 0.05).clamp(0.12, 0.25);
    final bottomAlpha = (opacity - 0.05).clamp(0.12, 0.25);
    final baseColor = tintColor ?? AppColors.pureWhite;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseColor.withValues(alpha: topAlpha),
            baseColor.withValues(alpha: bottomAlpha),
          ],
        ),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: CustomPaint(
        foregroundPainter: _GlassSheenPainter(borderRadius: borderRadius),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );

    if (enableBlur) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppSpacing.glassBlurSigma,
          sigmaY: AppSpacing.glassBlurSigma,
        ),
        child: surface,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: surface,
      ),
    );
  }
}

class _GlassSheenPainter extends CustomPainter {
  const _GlassSheenPainter({required this.borderRadius});

  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    canvas.save();
    canvas.clipRRect(rrect);

    // Subtle top specular highlight band.
    final topHeight = (size.height * 0.28).clamp(AppSpacing.md, AppSpacing.xxl);
    final topRect = Rect.fromLTWH(0, 0, size.width, topHeight);
    final topPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.glassTopHighlight,
          AppColors.transparent,
        ],
      ).createShader(topRect);
    canvas.drawRect(topRect, topPaint);

    // Soft inner luminous edge glow using lightweight layered strokes (zero MaskFilter.blur).
    final innerRRect = rrect.deflate(AppSpacing.borderThin);
    final innerGlowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.xxs
      ..color = AppColors.glassInnerGlow.withValues(alpha: 0.22);
    canvas.drawRRect(innerRRect, innerGlowPaint);

    final innerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSpacing.borderThin
      ..color = AppColors.glassInnerGlow.withValues(alpha: 0.42);
    canvas.drawRRect(rrect.deflate(AppSpacing.borderThin * 2), innerRimPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassSheenPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius;
  }
}
