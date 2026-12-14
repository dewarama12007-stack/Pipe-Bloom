import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/app.dart';
import 'package:pipe_bloom/core/l10n/app_localizations.dart';
import 'package:pipe_bloom/features/design_gallery/design_gallery_screen.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/features/level_select/level_select_screen.dart';
import 'package:pipe_bloom/features/menu/menu_screen.dart';
import 'package:pipe_bloom/features/settings/settings_screen.dart';
import 'package:pipe_bloom/shared/glass/glass.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: PipeBloomApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('app launches on MenuScreen and navigates across all features', (
    tester,
  ) async {
    const l10n = AppLocalizations.en;
    await _pumpApp(tester);

    expect(find.byType(MenuScreen), findsOneWidget);
    expect(find.text(l10n.appTitle), findsOneWidget);

    // Menu -> Level Select
    await tester.tap(find.widgetWithText(GlassButton, l10n.levels));
    await tester.pumpAndSettle();
    expect(find.byType(LevelSelectScreen), findsOneWidget);

    // Level Select -> Gameplay (Level 1 unlocked)
    await tester.tap(find.byKey(const ValueKey('level_tile_1')));
    await tester.pumpAndSettle();
    expect(find.byType(GameplayScreen), findsOneWidget);

    // Gameplay -> Pause dialog -> Exit to Level Select
    await tester.tap(find.byTooltip(l10n.pause));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(GlassButton, l10n.exitToLevels));
    await tester.pumpAndSettle();
    expect(find.byType(LevelSelectScreen), findsOneWidget);

    // Level Select -> Settings
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    // Settings -> Back -> Level Select -> Back -> Menu
    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);

    // Menu -> Debug Design Gallery
    await tester.tap(find.widgetWithText(TextButton, l10n.designGallery));
    await tester.pumpAndSettle();
    expect(find.byType(DesignGalleryScreen), findsOneWidget);
  });

  testWidgets('unknown named route falls back to MenuScreen', (tester) async {
    await _pumpApp(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.pushNamed('/does-not-exist'));
    await tester.pumpAndSettle();

    expect(find.byType(MenuScreen), findsOneWidget);
  });
}
