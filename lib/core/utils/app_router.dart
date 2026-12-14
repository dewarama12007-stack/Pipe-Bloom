import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pipe_bloom/core/constants/app_routes.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/features/design_gallery/design_gallery_screen.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/level_select/level_select_screen.dart';
import 'package:pipe_bloom/features/menu/menu_screen.dart';
import 'package:pipe_bloom/features/settings/settings_screen.dart';
import 'package:pipe_bloom/game/game.dart';

/// Centralized named router with smooth fade + slight-scale page transitions.
abstract final class AppRouter {
  /// Generates routes for all named paths in [AppRoutes].
  static Route<void> onGenerateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      AppRoutes.menu => const MenuScreen(),
      AppRoutes.levelSelect => const LevelSelectScreen(),
      AppRoutes.gameplay => GameplayScreen(
        initialLevelId: settings.arguments is int
            ? (settings.arguments! as int).clamp(1, LevelCatalog.totalLevels)
            : null,
      ),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.designGallery =>
        kDebugMode ? const DesignGalleryScreen() : const MenuScreen(),
      _ => const MenuScreen(),
    };

    return _buildFadeScaleRoute(page: page, settings: settings);
  }

  /// Fallback route handler when an unrecognized route name is requested.
  static Route<void> onUnknownRoute(RouteSettings settings) {
    return _buildFadeScaleRoute(
      page: const MenuScreen(),
      settings: settings,
    );
  }

  static PageRoute<void> _buildFadeScaleRoute({
    required Widget page,
    required RouteSettings settings,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: AppSpacing.pageTransitionDuration,
      reverseTransitionDuration: AppSpacing.pageReverseDuration,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, animation, _, child) {
        if (MediaQuery.disableAnimationsOf(context)) {
          return child;
        }
        final fadeAnim = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        final scaleAnim = animation.drive(
          Tween<double>(
            begin: AppSpacing.pageTransitionScale,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOutCubic)),
        );
        return FadeTransition(
          opacity: fadeAnim,
          child: ScaleTransition(
            scale: scaleAnim,
            child: child,
          ),
        );
      },
    );
  }
}
