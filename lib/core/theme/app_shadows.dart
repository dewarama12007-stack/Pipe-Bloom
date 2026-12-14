import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';

/// Elevation and luminous glow shadow tokens for Liquid Glass surfaces.
abstract final class AppShadows {
  /// Soft layered shadow beneath floating `GlassCard` panels.
  static const List<BoxShadow> glassCard = [
    BoxShadow(
      color: AppColors.glassShadow,
      blurRadius: 28,
      spreadRadius: -4,
      offset: Offset(0, 12),
    ),
    BoxShadow(
      color: AppColors.glassShadowClose,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Subtle floating shadow for `GlassTopBar`.
  static const List<BoxShadow> glassTopBar = [
    BoxShadow(
      color: AppColors.glassShadow,
      blurRadius: 20,
      spreadRadius: -4,
      offset: Offset(0, 8),
    ),
  ];

  /// Deep floating shadow for modal `GlassDialog` panels.
  static const List<BoxShadow> glassDialog = [
    BoxShadow(
      color: AppColors.glassShadow,
      blurRadius: 40,
      spreadRadius: -6,
      offset: Offset(0, 20),
    ),
    BoxShadow(
      color: AppColors.glassShadowClose,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Aqua outer glow beneath primary `GlassButton`.
  static const List<BoxShadow> primaryButton = [
    BoxShadow(
      color: AppColors.aquaGlow,
      blurRadius: 20,
      spreadRadius: -2,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: AppColors.glassShadowClose,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Tightened glow while primary `GlassButton` is pressed.
  static const List<BoxShadow> primaryButtonPressed = [
    BoxShadow(
      color: AppColors.aquaGlow,
      blurRadius: 10,
      spreadRadius: -2,
      offset: Offset(0, 3),
    ),
  ];

  /// Delicate lift shadow for secondary `GlassButton`.
  static const List<BoxShadow> secondaryButton = [
    BoxShadow(
      color: AppColors.glassShadow,
      blurRadius: 16,
      spreadRadius: -4,
      offset: Offset(0, 6),
    ),
  ];

  /// Soft shadow for circular `GlassIconButton`.
  static const List<BoxShadow> iconButton = [
    BoxShadow(
      color: AppColors.glassShadow,
      blurRadius: 12,
      spreadRadius: -2,
      offset: Offset(0, 4),
    ),
  ];
}
