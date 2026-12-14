import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/app.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/storage/progress_repository.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/gameplay/widgets/tutorial_overlay.dart';
import 'package:pipe_bloom/features/gameplay/widgets/win_result_dialog.dart';
import 'package:pipe_bloom/features/level_select/level_select_screen.dart';
import 'package:pipe_bloom/features/menu/menu_screen.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// End-to-end integration test: launches the real app from fresh local storage,
/// plays Level 1 to completion, restarts the app from a freshly hydrated
/// [ProgressRepository], and verifies earned stars, unlock progression, and
/// seen tutorial state all survive restart.
void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'launch app -> play Level 1 to completion -> restart -> progress persisted',
    (tester) async {
      // Session 1: fresh first-launch SharedPreferences.
      SharedPreferences.setMockInitialValues({});
      final repo1 = (await tester.runAsync(ProgressRepository.create))!;
      final settings1 = SettingsController.fromRepository(repo1);
      final progress1 = ProgressController.fromRepository(repo1);
      addTearDown(settings1.dispose);
      addTearDown(progress1.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: PipeBloomApp(
            settingsController: settings1,
            progressController: progress1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Main Menu reflects first-launch state.
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.text('Play · Level 1'), findsOneWidget);
      expect(find.text('0 / 90 Blooms'), findsOneWidget);

      // 2. Tap Play -> opens Level 1 with first-launch tutorial overlay.
      await tester.tap(find.widgetWithText(GlassButton, 'Play · Level 1'));
      await tester.pumpAndSettle();
      expect(find.byType(GameplayScreen), findsOneWidget);
      expect(find.byType(TutorialOverlay), findsOneWidget);

      await tester.tap(
        find.widgetWithText(GlassButton, AppLocalizations.en.tutorialGotIt),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorialOverlay), findsNothing);

      // 3. Solve Level 1 end-to-end using optimal clockwise rotations.
      final level1 = LevelCatalog.byId(1);
      for (final pos in level1.solutionPositions) {
        final tile = level1.tiles[pos.row][pos.col];
        if (!tile.canRotate) {
          continue;
        }
        final turns = minClockwiseRotationsToMatch(
          tile.type,
          tile.rotation,
          level1.solutionRotations[pos.row][pos.col],
        );
        final finder = find.byKey(ValueKey('tile_1_${pos.row}_${pos.col}'));
        for (var i = 0; i < turns; i++) {
          await tester.tap(finder);
          await tester.pump(const Duration(milliseconds: 30));
        }
      }
      await tester.pumpAndSettle();

      // 4. Win dialog appears with 3 earned stars; return to Main Menu.
      expect(find.byType(WinResultDialog), findsOneWidget);
      expect(find.text('Level Complete!'), findsOneWidget);
      await tester.tap(find.widgetWithText(GlassButton, 'Menu'));
      await tester.pumpAndSettle();

      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.text('Play · Level 2'), findsOneWidget);
      expect(find.text('3 / 90 Blooms'), findsOneWidget);

      // Flush persisted SharedPreferences writes.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      // Session 2: simulate full app restart with brand-new repository & controllers.
      final repo2 = (await tester.runAsync(ProgressRepository.create))!;
      final settings2 = SettingsController.fromRepository(repo2);
      final progress2 = ProgressController.fromRepository(repo2);
      addTearDown(settings2.dispose);
      addTearDown(progress2.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: PipeBloomApp(
            key: const ValueKey('restarted_app'),
            settingsController: settings2,
            progressController: progress2,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 5. Verify progress survived full restart in Menu and Level Select.
      expect(find.text('Play · Level 2'), findsOneWidget);
      expect(find.text('3 / 90 Blooms'), findsOneWidget);
      expect(progress2.starsFor(1), 3);
      expect(progress2.isUnlocked(2), isTrue);
      expect(progress2.isUnlocked(3), isFalse);
      expect(progress2.shouldShowTutorialFor(1), isFalse);

      await tester.tap(find.widgetWithText(GlassButton, 'Levels'));
      await tester.pumpAndSettle();
      expect(find.byType(LevelSelectScreen), findsOneWidget);

      // Level 2 opens cleanly while Level 3 stays locked.
      await tester.tap(find.byKey(const ValueKey('level_tile_3')));
      await tester.pumpAndSettle();
      expect(find.byType(LevelSelectScreen), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('level_tile_2')));
      await tester.pumpAndSettle();
      expect(find.byType(GameplayScreen), findsOneWidget);
      expect(find.text('Level 2'), findsOneWidget);
    },
  );
}
