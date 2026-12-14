import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/app.dart';
import 'package:pipe_bloom/core/audio/audio_backend.dart';
import 'package:pipe_bloom/core/audio/audio_service.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/theme/app_theme.dart';
import 'package:pipe_bloom/features/gameplay/gameplay_screen.dart';
import 'package:pipe_bloom/game/game.dart';
import 'package:provider/provider.dart';

class _FakeAudioBackend implements AudioBackend {
  final List<SfxSpec> preloadedSpecs = [];
  final List<String> playedSfx = [];
  int musicStartCount = 0;
  int musicPauseCount = 0;
  int musicResumeCount = 0;
  int musicStopCount = 0;
  bool disposed = false;

  @override
  Future<void> preloadSfx(List<SfxSpec> specs) async {
    preloadedSpecs.addAll(specs);
  }

  @override
  Future<void> playSfx(String assetPath, {required double volume}) async {
    playedSfx.add(assetPath);
  }

  @override
  Future<void> startMusic(String assetPath, {required double volume}) async {
    musicStartCount++;
  }

  @override
  Future<void> pauseMusic() async {
    musicPauseCount++;
  }

  @override
  Future<void> resumeMusic() async {
    musicResumeCount++;
  }

  @override
  Future<void> stopMusic() async {
    musicStopCount++;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

Level _oneMoveLevel() {
  const tiles = [
    [
      Tile(type: PipeType.source, row: 0, col: 0, rotation: 1, isLocked: true),
      Tile(type: PipeType.straight, row: 0, col: 1),
      Tile(type: PipeType.flower, row: 0, col: 2, rotation: 3, isLocked: true),
    ],
    [
      Tile(type: PipeType.elbow, row: 1, col: 0),
      Tile(type: PipeType.empty, row: 1, col: 1),
      Tile(type: PipeType.empty, row: 1, col: 2),
    ],
  ];
  return Level(
    id: 1,
    width: 3,
    height: 2,
    tiles: tiles,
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

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AudioService preloading, spam safety, toggles, and lifecycle', () {
    test('preloads all SFX within Android SoundPool stream budget', () async {
      final settings = SettingsController();
      final backend = _FakeAudioBackend();
      final audio = AudioService(settings: settings, backend: backend);
      addTearDown(settings.dispose);
      addTearDown(audio.dispose);

      await audio.initialize();

      expect(backend.preloadedSpecs.length, SoundEffect.values.length);
      final totalVoices = backend.preloadedSpecs.fold<int>(
        0,
        (sum, spec) => sum + spec.voices,
      );
      // Must stay within Android SoundPool's MAX_STREAMS = 32.
      expect(totalVoices, lessThanOrEqualTo(32));
      expect(backend.musicStartCount, 1);
      expect(audio.isMusicPlaying, isTrue);
    });

    test('never drops rapid rotate, buttonTap, or undo spam', () async {
      final settings = SettingsController();
      final backend = _FakeAudioBackend();
      var now = DateTime(2026);
      final audio = AudioService(
        settings: settings,
        backend: backend,
        clock: () => now,
      );
      addTearDown(settings.dispose);
      addTearDown(audio.dispose);

      await audio.initialize();

      // 25 rapid rotate taps at 20ms intervals must all play.
      await Future.wait([
        for (var i = 0; i < 25; i++)
          () {
            now = now.add(const Duration(milliseconds: 20));
            return audio.playSfx(SoundEffect.rotate);
          }(),
      ]);
      expect(
        backend.playedSfx
            .where((p) => p == SoundEffect.rotate.assetPath)
            .length,
        25,
      );

      // Anti-mud guard coalesces waterConnect within 90ms while preserving rotate.
      backend.playedSfx.clear();
      await audio.playWaterConnected();
      now = now.add(const Duration(milliseconds: 30));
      await audio.playWaterConnected();
      now = now.add(const Duration(milliseconds: 100));
      await audio.playWaterConnected();

      expect(
        backend.playedSfx
            .where((p) => p == SoundEffect.rotate.assetPath)
            .length,
        3,
      );
      expect(
        backend.playedSfx
            .where((p) => p == SoundEffect.waterConnect.assetPath)
            .length,
        2,
      );
    });

    test('respects sound and music toggles immediately', () async {
      final settings = SettingsController();
      final backend = _FakeAudioBackend();
      final audio = AudioService(settings: settings, backend: backend);
      addTearDown(settings.dispose);
      addTearDown(audio.dispose);

      await audio.initialize();

      for (final effect in SoundEffect.values) {
        await audio.playSfx(effect);
      }
      expect(backend.playedSfx.length, SoundEffect.values.length);

      settings.setSoundEnabled(false);
      await audio.playSfx(SoundEffect.rotate);
      expect(backend.playedSfx.length, SoundEffect.values.length);

      settings.setMusicEnabled(false);
      await Future<void>.delayed(Duration.zero);
      expect(backend.musicPauseCount, 1);
      expect(audio.isMusicPlaying, isFalse);

      settings.setMusicEnabled(true);
      await Future<void>.delayed(Duration.zero);
      expect(backend.musicResumeCount, 1);
      expect(audio.isMusicPlaying, isTrue);
    });

    test('pauses music in background and resumes only when enabled', () async {
      final settings = SettingsController();
      final backend = _FakeAudioBackend();
      final audio = AudioService(settings: settings, backend: backend);
      addTearDown(settings.dispose);
      addTearDown(audio.dispose);

      await audio.initialize();
      await audio.handleLifecycleState(AppLifecycleState.paused);
      expect(audio.isMusicPlaying, isFalse);
      expect(backend.musicPauseCount, 1);

      await audio.playSfx(SoundEffect.buttonTap);
      expect(backend.playedSfx, isEmpty);

      await audio.handleLifecycleState(AppLifecycleState.resumed);
      expect(audio.isMusicPlaying, isTrue);
      expect(backend.musicResumeCount, 1);

      await audio.handleLifecycleState(AppLifecycleState.paused);
      settings.setMusicEnabled(false);
      await audio.handleLifecycleState(AppLifecycleState.resumed);
      expect(audio.isMusicPlaying, isFalse);
      expect(backend.musicResumeCount, 1);
    });
  });

  group('App lifecycle and gameplay audio/haptics integration', () {
    testWidgets('PipeBloomApp forwards lifecycle changes to AudioService', (
      tester,
    ) async {
      final settings = SettingsController();
      final backend = _FakeAudioBackend();
      final audio = AudioService(settings: settings, backend: backend);
      addTearDown(settings.dispose);
      addTearDown(audio.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: PipeBloomApp(
            settingsController: settings,
            audioService: audio,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(backend.preloadedSpecs.length, SoundEffect.values.length);
      expect(backend.musicStartCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(backend.musicPauseCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(backend.musicResumeCount, 1);
    });

    testWidgets('rapid taps, toggle mute, and win trigger expected SFX/haptics', (
      tester,
    ) async {
      final hapticCalls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            hapticCalls.add('${call.arguments}');
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final settings = SettingsController();
      final progress = ProgressController();
      final backend = _FakeAudioBackend();
      final audio = AudioService(settings: settings, backend: backend);
      addTearDown(settings.dispose);
      addTearDown(progress.dispose);
      addTearDown(audio.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsController>.value(value: settings),
            ChangeNotifierProvider<ProgressController>.value(value: progress),
            Provider<AudioService>.value(value: audio),
          ],
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MaterialApp(
              theme: AppTheme.light,
              home: GameplayScreen(initialLevel: _oneMoveLevel()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Rapidly spam decoy tile 10 times -> all 10 rotate SFX fire.
      for (var i = 0; i < 10; i++) {
        await tester.tap(find.byKey(const ValueKey('tile_1_1_0')));
        await tester.pump(const Duration(milliseconds: 25));
      }
      expect(
        backend.playedSfx
            .where((p) => p == SoundEffect.rotate.assetPath)
            .length,
        10,
      );
      expect(hapticCalls, contains('HapticFeedbackType.selectionClick'));

      // 2. Toggle BOTH sound and vibration OFF -> next rotate emits neither.
      backend.playedSfx.clear();
      hapticCalls.clear();
      settings
        ..setSoundEnabled(false)
        ..setVibrationEnabled(false);

      await tester.tap(find.byKey(const ValueKey('tile_1_1_0')));
      await tester.pump();
      expect(backend.playedSfx, isEmpty);
      expect(hapticCalls, isEmpty);

      // 3. Re-enable and solve the level -> bloom + win SFX + heavy win haptic.
      settings
        ..setSoundEnabled(true)
        ..setVibrationEnabled(true);

      await tester.tap(find.byKey(const ValueKey('tile_1_0_1')));
      await tester.pumpAndSettle();
      expect(
        backend.playedSfx,
        containsAll([SoundEffect.bloom.assetPath, SoundEffect.win.assetPath]),
      );
      expect(hapticCalls, contains('HapticFeedbackType.heavyImpact'));
    });
  });
}
