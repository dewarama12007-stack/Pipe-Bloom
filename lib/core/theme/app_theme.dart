import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';

/// Application-wide Material theme configured with Pipe Bloom design tokens.
abstract final class AppTheme {
  /// Rounded friendly typography scale using Nunito via `google_fonts`.
  static TextTheme get textTheme {
    final base = GoogleFonts.nunitoTextTheme();
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
        height: 1.15,
        color: AppColors.deepTeal,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        height: 1.2,
        color: AppColors.deepTeal,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: AppColors.deepTeal,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: AppColors.deepTeal,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: AppColors.deepTeal,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: AppColors.deepTealMuted,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.45,
        color: AppColors.deepTeal,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.45,
        color: AppColors.deepTealMuted,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.1,
        color: AppColors.deepTeal,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: AppColors.deepTealMuted,
      ),
    );
  }

  static ThemeData? _light;

  /// Light Liquid Glass garden theme for Pipe Bloom (lazily cached).
  static ThemeData get light => _light ??= _buildLightTheme();

  static ThemeData _buildLightTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepTeal,
      onPrimary: AppColors.pureWhite,
      primaryContainer: AppColors.sky,
      onPrimaryContainer: AppColors.deepTeal,
      secondary: AppColors.blossomPink,
      onSecondary: AppColors.pureWhite,
      secondaryContainer: AppColors.lavender,
      onSecondaryContainer: AppColors.deepTeal,
      tertiary: AppColors.waterAqua,
      onTertiary: AppColors.deepTeal,
      tertiaryContainer: AppColors.mint,
      onTertiaryContainer: AppColors.deepTeal,
      error: AppColors.blossomPink,
      onError: AppColors.pureWhite,
      surface: AppColors.mint,
      onSurface: AppColors.deepTeal,
      surfaceContainerHighest: AppColors.glassFill,
      onSurfaceVariant: AppColors.deepTealMuted,
      outline: AppColors.glassBorder,
    );

    final typography = textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.mint,
      textTheme: typography,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.transparent,
        foregroundColor: AppColors.deepTeal,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: typography.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          textStyle: typography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          foregroundColor: AppColors.deepTeal,
          side: const BorderSide(
            color: AppColors.glassBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          ),
          textStyle: typography.labelLarge,
        ),
      ),
    );
  }
}
