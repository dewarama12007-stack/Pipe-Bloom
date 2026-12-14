import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';

/// Visual emphasis variants for [GlassButton].
enum GlassButtonVariant {
  /// Luminous aqua glow call-to-action button.
  primary,

  /// Frosted translucent glass secondary action button.
  secondary,
}

/// Interactive Liquid Glass button with press scale feedback, liquid tap
/// ripple + diagonal shine sweep, and a 48px+ touch target.
///
/// Omits `BackdropFilter` so dense screens stay locked at 60–120fps.
class GlassButton extends StatefulWidget {
  /// Creates a [GlassButton].
  const GlassButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = GlassButtonVariant.primary,
    this.icon,
    this.expanded = true,
  });

  /// Button label displayed in high-contrast deep teal typography.
  final String label;

  /// Callback invoked on tap; `null` renders the disabled state.
  final VoidCallback? onPressed;

  /// Visual style variant ([GlassButtonVariant.primary] or `secondary`).
  final GlassButtonVariant variant;

  /// Optional leading icon rendered beside [label].
  final IconData? icon;

  /// Whether the button stretches to fill available horizontal width.
  final bool expanded;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rippleController;
  bool _isPressed = false;
  Offset _tapOrigin = Offset.zero;

  bool get _isDisabled => widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_isDisabled || _isPressed == value) {
      return;
    }
    setState(() => _isPressed = value);
  }

  void _handleTapDown(TapDownDetails details) {
    if (_isDisabled) {
      return;
    }
    _tapOrigin = details.localPosition;
    _setPressed(true);
    if (!MediaQuery.disableAnimationsOf(context)) {
      _rippleController.forward(from: 0);
    }
  }

  void _handleTap() {
    if (_isDisabled) {
      return;
    }
    AppHaptics.light(context);
    final audio = AudioService.maybeOf(context);
    if (audio != null) {
      unawaited(audio.playSfx(SoundEffect.buttonTap));
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppSpacing.radiusButton);
    final isPrimary = widget.variant == GlassButtonVariant.primary;

    final foregroundColor = _isDisabled
        ? AppColors.deepTealDisabled
        : AppColors.deepTeal;

    final gradientColors = _resolveGradientColors(isPrimary);
    final borderColor = _resolveBorderColor(isPrimary);
    final shadows = _resolveShadows(isPrimary);

    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: AppSpacing.iconSm, color: foregroundColor),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(color: foregroundColor),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: !_isDisabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isDisabled ? null : _handleTap,
        onTapDown: _handleTapDown,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedScale(
          scale: _isPressed ? AppSpacing.buttonPressScale : 1,
          duration: AppSpacing.pressDuration,
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: AppSpacing.pressDuration,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.buttonHeight,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              ),
              border: Border.all(color: borderColor),
              boxShadow: shadows,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!_isDisabled)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: AppSpacing.lg,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.glassTopHighlight.withValues(
                                alpha: _isPressed ? 0.55 : 0.42,
                              ),
                              AppColors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (!_isDisabled)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _LiquidRippleShinePainter(
                          progress: _rippleController,
                          origin: _tapOrigin,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: content,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Color> _resolveGradientColors(bool isPrimary) {
    if (_isDisabled) {
      return isPrimary
          ? const [AppColors.aquaButtonDisabled, AppColors.glassFillDisabled]
          : const [AppColors.glassFillDisabled, AppColors.glassFillDisabled];
    }
    if (isPrimary) {
      return _isPressed
          ? const [AppColors.aquaButtonBottom, AppColors.aquaButtonPressed]
          : const [AppColors.aquaButtonTop, AppColors.aquaButtonBottom];
    }
    return _isPressed
        ? const [AppColors.glassFillPressed, AppColors.glassFill]
        : const [AppColors.glassFillHigh, AppColors.glassFillLow];
  }

  Color _resolveBorderColor(bool isPrimary) {
    if (_isDisabled) {
      return AppColors.glassBorderSubtle;
    }
    return isPrimary ? AppColors.aquaBorder : AppColors.glassBorder;
  }

  List<BoxShadow> _resolveShadows(bool isPrimary) {
    if (_isDisabled) {
      return const [];
    }
    if (isPrimary) {
      return _isPressed
          ? AppShadows.primaryButtonPressed
          : AppShadows.primaryButton;
    }
    return _isPressed ? const [] : AppShadows.secondaryButton;
  }
}

class _LiquidRippleShinePainter extends CustomPainter {
  _LiquidRippleShinePainter({
    required this.progress,
    required this.origin,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1 || size.isEmpty) {
      return;
    }

    final ease = Curves.easeOutCubic.transform(t);
    final fade = (1 - t).clamp(0.0, 1.0);
    final center = origin == Offset.zero
        ? Offset(size.width * 0.5, size.height * 0.5)
        : origin;

    // Expanding liquid water-ripple circle.
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) * 0.65;
    canvas.drawCircle(
      center,
      maxRadius * ease,
      Paint()..color = AppColors.pureWhite.withValues(alpha: 0.28 * fade),
    );

    // Subtle diagonal glass shine band sweeping left -> right.
    final bandWidth = size.width * 0.28;
    final x = -bandWidth + (size.width + bandWidth * 2) * ease;
    final shineRect = Rect.fromLTWH(x, 0, bandWidth, size.height);
    canvas.drawRect(
      shineRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppColors.transparent,
            AppColors.pureWhite.withValues(alpha: 0.34 * fade),
            AppColors.transparent,
          ],
        ).createShader(shineRect),
    );
  }

  @override
  bool shouldRepaint(_LiquidRippleShinePainter oldDelegate) {
    return oldDelegate.origin != origin || oldDelegate.progress != progress;
  }
}
