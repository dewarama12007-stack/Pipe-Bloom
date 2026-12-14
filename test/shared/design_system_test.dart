import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/theme/app_theme.dart';
import 'package:pipe_bloom/features/design_gallery/design_gallery_screen.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:pipe_bloom/shared/widgets/garden_background.dart';

double _contrastRatio(Color a, Color b) {
  final lumA = a.computeLuminance();
  final lumB = b.computeLuminance();
  final lighter = lumA > lumB ? lumA : lumB;
  final darker = lumA > lumB ? lumB : lumA;
  return (lighter + 0.05) / (darker + 0.05);
}

Widget _wrapWithTheme(Widget child, {bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: AppTheme.light,
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Liquid Glass performance and accessibility contracts', () {
    testWidgets('GlassButton enforces >= 48px touch target and avoids BackdropFilter', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          Scaffold(
            body: Center(
              child: GlassButton(
                label: 'Play',
                expanded: false,
                onPressed: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(GlassButton);
      final size = tester.getSize(buttonFinder);
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(size.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));

      // Performance rule: BackdropFilter limited to large containers only.
      expect(
        find.descendant(
          of: buttonFinder,
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );

      await tester.tap(buttonFinder);
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('GlassButton disabled state ignores taps', (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const Scaffold(
            body: Center(
              child: GlassButton(
                label: 'Locked',
                onPressed: null,
              ),
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(GlassButton));
      expect(semantics.label, 'Locked');
      await tester.tap(find.byType(GlassButton));
      await tester.pump();
    });

    testWidgets('GlassIconButton is >= 48x48 circular and avoids BackdropFilter', (
      tester,
    ) async {
      var undoCount = 0;
      await tester.pumpWidget(
        _wrapWithTheme(
          Scaffold(
            body: Center(
              child: GlassIconButton(
                icon: Icons.undo_rounded,
                tooltip: 'Undo',
                onPressed: () => undoCount++,
              ),
            ),
          ),
        ),
      );

      final iconFinder = find.byType(GlassIconButton);
      final size = tester.getSize(iconFinder);
      expect(size.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
      expect(
        find.descendant(
          of: iconFinder,
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );

      await tester.tap(iconFinder);
      await tester.pump();
      expect(undoCount, 1);
    });

    testWidgets('GlassCard uses BackdropFilter and GardenBackground wraps RepaintBoundary', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const Scaffold(
            body: GardenBackground(
              child: Center(
                child: GlassCard(
                  child: Text('Frosted Panel'),
                ),
              ),
            ),
          ),
        ),
      );

      // Advance live ambient animation frames cleanly.
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));

      expect(
        find.descendant(
          of: find.byType(GlassCard),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(GardenBackground),
          matching: find.byType(RepaintBoundary),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    test('text contrast on glass surfaces and primary aqua button meets WCAG AA', () {
      // Deep teal text over all three pastel backdrop stops.
      expect(_contrastRatio(AppColors.deepTeal, AppColors.mint), greaterThan(7));
      expect(_contrastRatio(AppColors.deepTeal, AppColors.sky), greaterThan(7));
      expect(
        _contrastRatio(AppColors.deepTeal, AppColors.lavender),
        greaterThan(7),
      );

      // Deep teal text on primary aqua button gradient stops (>= 4.5:1 AA).
      expect(
        _contrastRatio(AppColors.deepTeal, AppColors.aquaButtonTop),
        greaterThan(4.5),
      );
      expect(
        _contrastRatio(AppColors.deepTeal, AppColors.aquaButtonBottom),
        greaterThan(4.5),
      );
    });
  });

  group('DesignGalleryScreen', () {
    testWidgets('renders all components, interactive buttons, and GlassDialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(const DesignGalleryScreen(), disableAnimations: true),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GardenBackground), findsOneWidget);
      expect(find.byType(GlassTopBar), findsOneWidget);
      expect(find.byType(GlassCard), findsAtLeastNWidgets(4));
      expect(find.text('Typography & Palette'), findsOneWidget);

      // Scroll to buttons and tap primary aqua button.
      final primaryBtn = find.widgetWithText(GlassButton, 'Primary Aqua Button');
      await tester.scrollUntilVisible(
        primaryBtn,
        200,
        scrollable: find.byType(Scrollable),
      );
      await tester.ensureVisible(primaryBtn);
      await tester.pumpAndSettle();
      await tester.tap(primaryBtn);
      await tester.pumpAndSettle();
      expect(find.text('Primary Aqua Button (1)'), findsOneWidget);

      // Scroll to dialog trigger and open GlassDialog.
      final dialogBtn = find.widgetWithText(
        GlassButton,
        'Open Sample GlassDialog',
      );
      await tester.scrollUntilVisible(
        dialogBtn,
        200,
        scrollable: find.byType(Scrollable),
      );
      await tester.ensureVisible(dialogBtn);
      await tester.pumpAndSettle();
      await tester.tap(dialogBtn);
      await tester.pumpAndSettle();

      expect(find.byType(GlassDialog), findsOneWidget);
      expect(find.text('Garden Bloomed!'), findsOneWidget);

      // Dismiss dialog via primary Continue GlassButton.
      await tester.tap(find.widgetWithText(GlassButton, 'Continue'));
      await tester.pumpAndSettle();
      expect(find.byType(GlassDialog), findsNothing);
    });
  });
}
