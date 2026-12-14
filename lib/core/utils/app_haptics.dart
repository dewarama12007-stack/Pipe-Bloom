import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:provider/provider.dart';

/// Centralized haptic helper respecting [SettingsController.vibrationEnabled].
abstract final class AppHaptics {
  /// Light impact feedback for primary buttons and level tiles.
  static void light(BuildContext context) {
    if (_isEnabled(context)) {
      HapticFeedback.lightImpact();
    }
  }

  /// Crisp selection tick for pipe rotations and icon buttons.
  static void selection(BuildContext context) {
    if (_isEnabled(context)) {
      HapticFeedback.selectionClick();
    }
  }

  /// Medium impact feedback for locked tile taps.
  static void medium(BuildContext context) {
    if (_isEnabled(context)) {
      HapticFeedback.mediumImpact();
    }
  }

  /// Celebratory heavy impact feedback on level win.
  static void heavy(BuildContext context) {
    if (_isEnabled(context)) {
      HapticFeedback.heavyImpact();
    }
  }

  static bool _isEnabled(BuildContext context) {
    try {
      return context.read<SettingsController>().vibrationEnabled;
    } on ProviderNotFoundException {
      return true;
    }
  }
}
