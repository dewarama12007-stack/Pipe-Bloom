import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/app.dart';
import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/gameplay/widgets/win_result_dialog.dart';
import 'package:pipe_bloom/features/level_select/level_select_screen.dart';
import 'package:pipe_bloom/features/menu/menu_screen.dart';
import 'package:pipe_bloom/features/settings/settings_screen.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';

Future<void> _solveCurrentLevel1(WidgetTester tester) async {
  final level1 = LevelCatalog.byId(1);
  for (final pos in level1.solutionPositions) {
    final startTile = level1.tiles[pos.row][pos.col];
    if (!startTile.canRotate) {
      continue;
    }
    final turns = minClockwiseRotationsToMatch(
      startTile.type,
      startTile.rotation,
      level1.solutionRotations[pos.row][pos.col],
    );
    final tileFinder = find.byKey(ValueKey('tile_1_${pos.row}_${pos.col}'));
    for (var t = 0; t < turns; t++) {
      await tester.tap(tileFinder);
      await tester.pump(const Duration(milliseconds: 40));
    }
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('ProgressController sequential unlocking', () {
    test('unlocks only the next sequential level and retains best stars', () {
      final progress = ProgressController();
      addTearDown(progress.dispose);

      expect(progress.latestUnlockedLevel, 1);
      expect(progress.isUnlocked(1), isTrue);
      expect(progress.isUnlocked(2), isFalse);

      progress.recordLevelWin(1, 3);
      expect(progress.latestUnlockedLevel, 2);
      expect(progress.isUnlocked(2), isTrue);
      expect(progress.isUnlocked(3), isFalse);
      expect(progress.starsFor(1), 3);

      // Replaying Level 1 with fewer stars preserves 3 stars & does not unlock 3.
      progress.recordLevelWin(1, 1);
      expect(progress.starsFor(1), 3);
      expect(progress.latestUnlockedLevel, 2);
      expect(progress.isUnlocked(3), isFalse);
    });
  });

  group('Full Stage 6 flow: menu -> levels -> play -> result -> next level', () {
    testWidgets('completing Level 1 unlocks Level 2 and updates Menu & Levels', (
      tester,
    ) async {
      final progress = ProgressController();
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

      // 1. Menu shows Play · Level 1
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(find.text('Play · Level 1'), findsOneWidget);

      // 2. Navigate to Level Select; locked Level 2 ignores taps
      await tester.tap(find.widgetWithText(GlassButton, 'Levels'));
      await tester.pumpAndSettle();
      expect(find.byType(LevelSelectScreen), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('level_tile_2')));
      await tester.pumpAndSettle();
      expect(find.byType(LevelSelectScreen), findsOneWidget);

      // Switch tabs to verify all 3 worlds render their 10 levels
      await tester.tap(find.text('Lotus Pond'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('level_tile_11')), findsOneWidget);

      await tester.tap(find.text('Sakura Hill'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('level_tile_21')), findsOneWidget);

      // Return to Spring Meadow and open Level 1
      await tester.tap(find.text('Spring Meadow'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('level_tile_1')));
      await tester.pumpAndSettle();
      expect(find.byType(GameplayScreen), findsOneWidget);

      // 3. Solve Level 1 -> WinResultDialog appears with "Level Complete!"
      await _solveCurrentLevel1(tester);
      expect(find.byType(WinResultDialog), findsOneWidget);
      expect(find.text('Level Complete!'), findsOneWidget);
      expect(find.widgetWithText(GlassButton, 'Next Level'), findsOneWidget);
      expect(find.widgetWithText(GlassButton, 'Replay'), findsOneWidget);
      expect(find.widgetWithText(GlassButton, 'Menu'), findsOneWidget);

      // Progress unlocked Level 2 (and NOT Level 3)
      expect(progress.latestUnlockedLevel, 2);
      expect(progress.starsFor(1), 3);
      expect(progress.isUnlocked(3), isFalse);

      // 4. Tap Next Level -> loads Level 2
      await tester.tap(find.widgetWithText(GlassButton, 'Next Level'));
      await tester.pumpAndSettle();
      expect(find.byType(WinResultDialog), findsNothing);
      expect(find.text('Level 2'), findsOneWidget);
    });
  });

  group('Settings toggles and English/Indonesian localization', () {
    testWidgets('toggles audio/vibration and switches app language live (en <-> id)', (
      tester,
    ) async {
      final settings = SettingsController();
      addTearDown(settings.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: PipeBloomApp(settingsController: settings),
        ),
      );
      await tester.pumpAndSettle();

      // Open Settings from Main Menu
      await tester.tap(find.widgetWithText(GlassButton, 'Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // Toggle Sound, Music, Vibration switches
      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(3));

      await tester.tap(switches.at(0));
      await tester.tap(switches.at(1));
      await tester.tap(switches.at(2));
      await tester.pumpAndSettle();

      expect(settings.soundEnabled, isFalse);
      expect(settings.musicEnabled, isFalse);
      expect(settings.vibrationEnabled, isFalse);

      // Switch language to Bahasa Indonesia
      await tester.tap(find.text(AppLocale.id.nativeName));
      await tester.pumpAndSettle();

      expect(settings.locale, AppLocale.id);
      expect(find.text(AppLocalizations.id.settings), findsOneWidget);
      expect(find.text(AppLocalizations.id.soundTitle), findsOneWidget);

      // Return to Main Menu -> Indonesian labels everywhere
      await tester.tap(find.byTooltip(AppLocalizations.id.back));
      await tester.pumpAndSettle();
      expect(find.text(AppLocalizations.id.playLevel(1)), findsOneWidget);
      expect(find.text(AppLocalizations.id.levels), findsOneWidget);
      expect(find.text(AppLocalizations.id.settings), findsOneWidget);

      // Open Level Select -> localized world name
      await tester.tap(
        find.widgetWithText(GlassButton, AppLocalizations.id.levels),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(AppLocalizations.id.worldName(WorldNames.springMeadow)),
        findsWidgets,
      );
    });
  });
}
