import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/app.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/storage/progress_repository.dart';
import 'package:pipe_bloom/core/theme/app_theme.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/gameplay/painters/droplet_burst_overlay.dart';
import 'package:pipe_bloom/features/gameplay/widgets/pause_dialog.dart';
import 'package:pipe_bloom/features/gameplay/widgets/tutorial_overlay.dart';
import 'package:pipe_bloom/features/gameplay/widgets/win_result_dialog.dart';
import 'package:pipe_bloom/features/level_select/level_select_screen.dart';
import 'package:pipe_bloom/features/menu/menu_screen.dart';
import 'package:pipe_bloom/features/settings/settings_screen.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildResponsiveHost({
  required Widget home,
  required Size size,
  double textScale = 1,
  ProgressController? progress,
  SettingsController? settings,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsController>.value(
        value: settings ?? SettingsController(),
      ),
      ChangeNotifierProvider<ProgressController>.value(
        value: progress ?? ProgressController(),
      ),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: MaterialApp(
        theme: AppTheme.light,
        home: home,
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Performance layer budget', () {
    testWidgets('GameplayScreen limits active BackdropFilter to at most 1', (
      tester,
    ) async {
      final progress = ProgressController(seenTutorialLevels: const {1, 2, 3});
      final settings = SettingsController();
      addTearDown(progress.dispose);
      addTearDown(settings.dispose);

      await tester.pumpWidget(
        _buildResponsiveHost(
          home: const GameplayScreen(initialLevelId: 1),
          size: const Size(390, 844),
          progress: progress,
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();

      // Reduced from 3 active BackdropFilters down to 1 (board tray only).
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byType(DropletBurstOverlay), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsAtLeastNWidgets(4));
    });
  });

  group('Tutorial overlay (Levels 1-3, shown once and skippable)', () {
    testWidgets('shows once per level 1-3, skips permanently, and persists', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final repo = await ProgressRepository.create();
      final progress = ProgressController.fromRepository(repo);
      final settings = SettingsController.fromRepository(repo);
      addTearDown(progress.dispose);
      addTearDown(settings.dispose);

      // Level 1 displays Tip 1 / 3.
      await tester.pumpWidget(
        _buildResponsiveHost(
          home: const GameplayScreen(initialLevelId: 1),
          size: const Size(400, 800),
          progress: progress,
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TutorialOverlay), findsOneWidget);
      expect(find.text('Tip 1 / 3'), findsOneWidget);

      // Dismiss with "Got it" -> hides Level 1 tip.
      await tester.tap(
        find.widgetWithText(GlassButton, AppLocalizations.en.tutorialGotIt),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorialOverlay), findsNothing);
      expect(progress.shouldShowTutorialFor(1), isFalse);
      expect(progress.shouldShowTutorialFor(2), isTrue);

      // Open Level 2 -> displays Tip 2 / 3; tap "Skip" -> hides 2 and 3 forever.
      await tester.pumpWidget(
        _buildResponsiveHost(
          home: const GameplayScreen(initialLevelId: 2),
          size: const Size(400, 800),
          progress: progress,
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tip 2 / 3'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(GlassButton, AppLocalizations.en.tutorialSkip),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorialOverlay), findsNothing);
      expect(progress.shouldShowTutorialFor(2), isFalse);
      expect(progress.shouldShowTutorialFor(3), isFalse);

      // Verify persisted across repository reload.
      await tester.pump();
      final reloaded = (await tester.runAsync(
        ProgressRepository.create,
      ))!
          .loadProgress();
      expect(reloaded.seenTutorialLevels, {1, 2, 3});
    });
  });

  group('Pause dialog, Android Back PopScope, and rapid taps', () {
    testWidgets('PopScope back & pause open PauseDialog without duplicates', (
      tester,
    ) async {
      final progress = ProgressController(seenTutorialLevels: const {1, 2, 3});
      final settings = SettingsController();
      addTearDown(progress.dispose);
      addTearDown(settings.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: PipeBloomApp(
            progressController: progress,
            settingsController: settings,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(GlassButton, 'Play · Level 1'));
      await tester.pumpAndSettle();
      expect(find.byType(GameplayScreen), findsOneWidget);

      // Simulate Android hardware back press -> opens PauseDialog.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(PauseDialog), findsOneWidget);

      // Resume closes PauseDialog cleanly.
      await tester.tap(
        find.widgetWithText(GlassButton, AppLocalizations.en.resume),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PauseDialog), findsNothing);

      // Rapid 8 taps on a rotatable tile remain stable and accurate.
      final firstRotatable = find.byKey(const ValueKey('tile_1_0_0'));
      for (var i = 0; i < 8; i++) {
        await tester.tap(firstRotatable);
      }
      await tester.pumpAndSettle();
      expect(find.text('8 / 16'), findsOneWidget);
    });
  });

  group('Accessibility semantics and responsive zero-overflow matrix', () {
    testWidgets('tiles expose non-color water status in semantics', (
      tester,
    ) async {
      final progress = ProgressController(seenTutorialLevels: const {1, 2, 3});
      final settings = SettingsController();
      addTearDown(progress.dispose);
      addTearDown(settings.dispose);

      await tester.pumpWidget(
        _buildResponsiveHost(
          home: const GameplayScreen(initialLevelId: 1),
          size: const Size(400, 800),
          progress: progress,
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();

      // Source tile (1, 0) on Level 1 announces filled water state explicitly.
      final sourceSemantics = tester.getSemantics(
        find.byKey(const ValueKey('tile_1_1_0')),
      );
      expect(sourceSemantics.label, contains('Water source'));
      expect(sourceSemantics.label, contains('filled with water'));
    });

    testWidgets('zero overflow across 360x640, 320x568, 1.6x text scale, and 1024x1366', (
      tester,
    ) async {
      final configs = <(Size, double)>[
        (const Size(360, 640), 1),
        (const Size(320, 568), 1),
        (const Size(360, 640), 1.6),
        (const Size(1024, 1366), 1.2),
      ];

      for (final (size, scale) in configs) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final progress = ProgressController(highestUnlockedLevel: 28);
        final settings = SettingsController();
        addTearDown(progress.dispose);
        addTearDown(settings.dispose);

        for (final screen in [
          const MenuScreen(),
          const LevelSelectScreen(),
          const GameplayScreen(initialLevelId: 1),
          const GameplayScreen(initialLevelId: 28),
          const SettingsScreen(),
          const Scaffold(
            body: PauseDialog(levelId: 1, worldKey: 'Spring Meadow'),
          ),
          const Scaffold(
            body: WinResultDialog(
              levelId: 1,
              worldName: 'Spring Meadow',
              moves: 14,
              parMoves: 16,
              stars: 3,
              hasNextLevel: true,
            ),
          ),
        ]) {
          await tester.pumpWidget(
            _buildResponsiveHost(
              home: screen,
              size: size,
              textScale: scale,
              progress: progress,
              settings: settings,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Unexpected layout error on ${screen.runtimeType} at $size @ ${scale}x',
          );
        }
      }
    });
  });
}
