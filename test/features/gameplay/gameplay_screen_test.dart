import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/core/theme/app_theme.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/gameplay/widgets/pipe_tile_widget.dart';
import 'package:pipe_bloom/features/gameplay/widgets/win_result_dialog.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';

/// Tiny 2x3 deterministic level with an isolated decoy elbow at (1,0) so we can
/// verify single-tile rotation rebuilds ONLY 1 tile out of 6.
Level _isolationTestLevel() {
  const startTiles = [
    [
      Tile(type: PipeType.source, row: 0, col: 0, rotation: 1, isLocked: true),
      Tile(type: PipeType.straight, row: 0, col: 1), // Needs 1 tap -> rot 1
      Tile(type: PipeType.flower, row: 0, col: 2, rotation: 3, isLocked: true),
    ],
    [
      Tile(type: PipeType.elbow, row: 1, col: 0), // Disconnected decoy pipe
      Tile(type: PipeType.empty, row: 1, col: 1),
      Tile(type: PipeType.empty, row: 1, col: 2),
    ],
  ];

  return Level(
    id: 1,
    width: 3,
    height: 2,
    tiles: startTiles,
    parMoves: 1,
    worldName: WorldNames.springMeadow,
    solutionRotations: const [
      [1, 1, 3],
      [0, 0, 0],
    ],
    solutionPositions: {
      const GridPos(0, 0),
      const GridPos(0, 1),
      const GridPos(0, 2),
    },
    seed: 1,
  );
}

Widget _wrapScreen(
  Widget child, {
  Size surfaceSize = const Size(400, 800),
  bool disableAnimations = true,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: surfaceSize,
      disableAnimations: disableAnimations,
    ),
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

  group('GameplayScreen end-to-end and performance contracts', () {
    testWidgets('rotating a disconnected tile rebuilds ONLY that 1 tile', (
      tester,
    ) async {
      final buildCounts = <GridPos, int>{};

      await tester.pumpWidget(
        _wrapScreen(
          GameplayScreen(
            initialLevel: _isolationTestLevel(),
            onTileBuild: (r, c) {
              final pos = GridPos(r, c);
              buildCounts[pos] = (buildCounts[pos] ?? 0) + 1;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Clear initial mount counts.
      buildCounts.clear();

      // Tap isolated decoy elbow at (1, 0).
      await tester.tap(find.byKey(const ValueKey('tile_1_1_0')));
      await tester.pump();

      // ONLY (1, 0) rebuilt; the other 5 tiles did NOT rebuild at all.
      expect(buildCounts.keys.toSet(), {const GridPos(1, 0)});
      expect(buildCounts[const GridPos(1, 0)], 1);
    });

    testWidgets('full Level 1 playable end-to-end -> win dialog -> Level 2', (
      tester,
    ) async {
      final level1 = LevelCatalog.byId(1);
      await tester.pumpWidget(
        _wrapScreen(const GameplayScreen(initialLevelId: 1)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Level 1'), findsOneWidget);

      // Solve Level 1 step-by-step using its generated solution rotations.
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
        final tileFinder = find.byKey(
          ValueKey('tile_1_${pos.row}_${pos.col}'),
        );
        for (var t = 0; t < turns; t++) {
          await tester.tap(tileFinder);
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await tester.pumpAndSettle();

      // Win dialog appears showing Level Complete! and Next Level action.
      expect(find.byType(WinResultDialog), findsOneWidget);
      expect(find.text('Level Complete!'), findsOneWidget);

      // Advance to Level 2 cleanly.
      await tester.tap(find.widgetWithText(GlassButton, 'Next Level'));
      await tester.pumpAndSettle();

      expect(find.byType(WinResultDialog), findsNothing);
      expect(find.text('Level 2'), findsOneWidget);
    });

    testWidgets('undo, hint, restart, and locked tile tap work in UI', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapScreen(GameplayScreen(initialLevel: _isolationTestLevel())),
      );
      await tester.pumpAndSettle();

      // Locked source tap leaves moves at 0 / 1.
      await tester.tap(find.byKey(const ValueKey('tile_1_0_0')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('0 / 1'), findsOneWidget);

      // Tap Hint highlights solution tile cleanly.
      await tester.tap(find.byTooltip('Hint'));
      await tester.pump();

      // Rotate decoy at (1,0) -> moves becomes 1 / 1.
      await tester.tap(find.byKey(const ValueKey('tile_1_1_0')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);

      // Undo -> moves back to 0 / 1.
      await tester.tap(find.byTooltip('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 1'), findsOneWidget);

      // Rotate decoy twice, then Restart -> moves back to 0 / 1.
      await tester.tap(find.byKey(const ValueKey('tile_1_1_0')));
      await tester.pump();
      await tester.tap(find.byTooltip('Restart'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 1'), findsOneWidget);
    });

    testWidgets('keeps strictly square tiles across phone and tablet sizes', (
      tester,
    ) async {
      for (final viewport in const [Size(360, 640), Size(800, 1280)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _wrapScreen(
            const GameplayScreen(initialLevelId: 28), // 7x7 Sakura Hill board
            surfaceSize: viewport,
          ),
        );
        await tester.pumpAndSettle();

        final tileSize = tester.getSize(find.byType(PipeTileWidget).first);
        expect(tileSize.width, greaterThan(20));
        expect((tileSize.width - tileSize.height).abs(), lessThan(0.5));
      }
    });
  });
}
