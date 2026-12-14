import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_shadows.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/utils/app_haptics.dart';

/// Circular Liquid Glass icon button (48px+ touch target) for quick actions
/// such as undo, hint, restart, back, and settings.
///
/// Omits `BackdropFilter` to keep repeated HUD icon controls lightweight.
class GlassIconButton extends StatefulWidget {
  /// Creates a circular [GlassIconButton].
  const GlassIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    super.key,
    this.isHighlighted = false,
    this.playTapSound = true,
    this.size = AppSpacing.iconButtonSize,
  }) : assert(
         size >= AppSpacing.minTouchTarget,
         'GlassIconButton must be at least 48px for accessible touch targets.',
       );

  /// Icon glyph displayed at the center.
  final IconData icon;

  /// Callback invoked on tap; `null` renders the disabled state.
  final VoidCallback? onPressed;

  /// Accessible label and long-press tooltip.
  final String tooltip;

  /// Optional aqua highlight style (e.g. for an active hint button).
  final bool isHighlighted;

  /// Whether to emit the default `buttonTap` SFX (disable when a custom SFX
  /// such as Undo or Hint is played by [onPressed]).
  final bool playTapSound;

  /// Button diameter (defaults to `AppSpacing.iconButtonSize` = 48).
  final double size;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _isPressed = false;

  bool get _isDisabled => widget.onPressed == null;

  void _setPressed(bool value) {
    if (_isDisabled || _isPressed == value) {
      return;
    }
    setState(() => _isPressed = value);
  }

  void _handleTap() {
    if (_isDisabled) {
      return;
    }
    AppHaptics.selection(context);
    if (widget.playTapSound) {
      final audio = AudioService.maybeOf(context);
      if (audio != null) {
        unawaited(audio.playSfx(SoundEffect.buttonTap));
      }
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _isDisabled
        ? AppColors.deepTealDisabled
        : AppColors.deepTeal;

    final colors = _resolveColors();
    final borderColor = _isDisabled
        ? AppColors.glassBorderSubtle
        : widget.isHighlighted
        ? AppColors.aquaBorder
        : AppColors.glassBorder;
    final shadows = _isDisabled
        ? const <BoxShadow>[]
        : widget.isHighlighted
        ? (_isPressed
              ? AppShadows.primaryButtonPressed
              : AppShadows.primaryButton)
        : (_isPressed ? const <BoxShadow>[] : AppShadows.iconButton);

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: !_isDisabled,
        label: widget.tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _isDisabled ? null : _handleTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: AnimatedScale(
            scale: _isPressed ? AppSpacing.iconButtonPressScale : 1,
            duration: AppSpacing.pressDuration,
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: AppSpacing.pressDuration,
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                border: Border.all(color: borderColor),
                boxShadow: shadows,
              ),
              child: Icon(
                widget.icon,
                size: AppSpacing.iconMd,
                color: iconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Color> _resolveColors() {
    if (_isDisabled) {
      return const [AppColors.glassFillDisabled, AppColors.glassFillDisabled];
    }
    if (widget.isHighlighted) {
      return _isPressed
          ? const [AppColors.aquaButtonBottom, AppColors.aquaButtonPressed]
          : const [AppColors.aquaButtonTop, AppColors.aquaButtonBottom];
    }
    return _isPressed
        ? const [AppColors.glassFillPressed, AppColors.glassFill]
        : const [AppColors.glassFillHigh, AppColors.glassFillLow];
  }
}
