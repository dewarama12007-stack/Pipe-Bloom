import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';
import 'package:pipe_bloom/core/theme/app_spacing.dart';
import 'package:pipe_bloom/core/theme/app_theme.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/gameplay/widgets/win_result_dialog.dart';
import 'package:pipe_bloom/features/level_select/widgets/level_tile_card.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';
import 'package:provider/provider.dart';

Widget _wrapTest(
  Widget child, {
  SettingsController? settings,
  ProgressController? progress,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsController>.value(
        value: settings ?? SettingsController(),
      ),
      ChangeNotifierProvider<ProgressController>.value(
        value: progress ?? ProgressController(seenTutorialLevels: const {1, 2, 3}),
      ),
    ],
    child: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('GlassButton widget tests', () {
    testWidgets('primary and secondary variants animate scale on press and invoke onPressed', (
      tester,
    ) async {
      var primaryTaps = 0;
      var secondaryTaps = 0;

      await tester.pumpWidget(
        _wrapTest(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassButton(
                label: 'Play Now',
                icon: Icons.play_arrow_rounded,
                onPressed: () => primaryTaps++,
              ),
              const SizedBox(height: AppSpacing.sm),
              GlassButton(
                label: 'Levels',
                variant: GlassButtonVariant.secondary,
                onPressed: () => secondaryTaps++,
              ),
              const SizedBox(height: AppSpacing.sm),
              const GlassButton(
                label: 'Disabled',
                onPressed: null,
              ),
            ],
          ),
        ),
      );

      final primaryFinder = find.widgetWithText(GlassButton, 'Play Now');
      final gesture = await tester.startGesture(tester.getCenter(primaryFinder));
      await tester.pump();

      final scaleWidget = tester.widget<AnimatedScale>(
        find.descendant(
          of: primaryFinder,
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scaleWidget.scale, AppSpacing.buttonPressScale);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(primaryTaps, 1);

      await tester.tap(find.widgetWithText(GlassButton, 'Levels'));
      await tester.pumpAndSettle();
      expect(secondaryTaps, 1);

      // Disabled button stays inert on tap.
      await tester.tap(find.widgetWithText(GlassButton, 'Disabled'));
      await tester.pumpAndSettle();
    });
  });

  group('LevelTileCard state tests', () {
    testWidgets('renders locked, current glowing, and 1-3 earned flower states', (
      tester,
    ) async {
      var lockedTapped = false;
      var currentTapped = false;
      var completedTapped = false;

      await tester.pumpWidget(
        _wrapTest(
          SizedBox(
            width: 320,
            height: 110,
            child: Row(
              children: [
                Expanded(
                  child: LevelTileCard(
                    key: const ValueKey('locked_tile'),
                    levelId: 4,
                    isUnlocked: false,
                    isCurrent: false,
                    stars: 0,
                    onTap: () => lockedTapped = true,
                  ),
                ),
                Expanded(
                  child: LevelTileCard(
                    key: const ValueKey('current_tile'),
                    levelId: 2,
                    isUnlocked: true,
                    isCurrent: true,
                    stars: 0,
                    onTap: () => currentTapped = true,
                  ),
                ),
                Expanded(
                  child: LevelTileCard(
                    key: const ValueKey('completed_tile'),
                    levelId: 1,
                    isUnlocked: true,
                    isCurrent: false,
                    stars: 2,
                    onTap: () => completedTapped = true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      // Locked tile displays padlock and ignores taps.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('locked_tile')),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('locked_tile')));
      expect(lockedTapped, isFalse);

      // Current tile is tappable and displays flower slots (no padlock).
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('current_tile')),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('current_tile')));
      expect(currentTapped, isTrue);

      // Completed tile with 2 stars tints exactly 2 flowers blossomPink + 1 inactive.
      final completedFlowers = tester
          .widgetList<Icon>(
            find.descendant(
              of: find.byKey(const ValueKey('completed_tile')),
              matching: find.byIcon(Icons.local_florist_rounded),
            ),
          )
          .toList();
      expect(completedFlowers.length, 3);
      expect(
        completedFlowers.where((i) => i.color == AppColors.blossomPink).length,
        2,
      );
      expect(
        completedFlowers.where((i) => i.color == AppColors.starInactive).length,
        1,
      );

      await tester.tap(find.byKey(const ValueKey('completed_tile')));
      expect(completedTapped, isTrue);
    });
  });

  group('WinResultDialog widget tests', () {
    testWidgets('shows stars, localized strings, and returns selected action', (
      tester,
    ) async {
      final settings = SettingsController(locale: AppLocale.id);
      addTearDown(settings.dispose);

      WinDialogAction? result;
      await tester.pumpWidget(
        _wrapTest(
          Builder(
            builder: (context) => GlassButton(
              label: 'Open',
              onPressed: () async {
                result = await WinResultDialog.show(
                  context: context,
                  levelId: 5,
                  worldName: WorldNames.springMeadow,
                  moves: 18,
                  parMoves: 14,
                  stars: 2,
                  hasNextLevel: true,
                );
              },
            ),
          ),
          settings: settings,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text(AppLocalizations.id.levelComplete), findsOneWidget);
      expect(find.textContaining('18 langkah (Par 14)'), findsOneWidget);

      final starIcons = tester
          .widgetList<Icon>(find.byIcon(Icons.star_rounded))
          .toList();
      expect(starIcons.length, 3);
      expect(starIcons.where((i) => i.color == AppColors.brass).length, 2);
      expect(
        starIcons.where((i) => i.color == AppColors.starInactive).length,
        1,
      );

      await tester.tap(
        find.widgetWithText(GlassButton, AppLocalizations.id.menu),
      );
      await tester.pumpAndSettle();
      expect(result, WinDialogAction.menu);
    });

    testWidgets('hides Next Level button on final level 30', (tester) async {
      await tester.pumpWidget(
        _wrapTest(
          const WinResultDialog(
            levelId: 30,
            worldName: WorldNames.sakuraHill,
            moves: 40,
            parMoves: 42,
            stars: 3,
            hasNextLevel: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Next Level'), findsNothing);
      expect(find.text('Replay'), findsOneWidget);
      expect(find.text('Menu'), findsOneWidget);
    });
  });

  group('Gameplay tap rotation interaction', () {
    testWidgets('tapping a rotatable pipe rotates it 90 degrees clockwise (+0.25 turns)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapTest(const GameplayScreen(initialLevelId: 1)),
      );
      await tester.pumpAndSettle();

      const targetKey = ValueKey('tile_1_0_0');
      final rotationFinder = find.descendant(
        of: find.byKey(targetKey),
        matching: find.byType(AnimatedRotation),
      );

      final beforeTurns = tester.widget<AnimatedRotation>(rotationFinder).turns;
      expect(find.text('0 / 16'), findsOneWidget);

      await tester.tap(find.byKey(targetKey));
      await tester.pumpAndSettle();

      final afterTurns = tester.widget<AnimatedRotation>(rotationFinder).turns;
      expect(afterTurns, closeTo(beforeTurns + 0.25, 0.0001));
      expect(find.text('1 / 16'), findsOneWidget);
    });
  });
}
