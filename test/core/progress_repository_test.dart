import 'package:flutter_test/flutter_test.dart';
import 'package:pipe_bloom/core/l10n/app_locale.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/storage/progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProgressRepository with mocked SharedPreferences', () {
    test('first launch returns clean defaults without throwing', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = await ProgressRepository.create();

      final progress = repo.loadProgress();
      expect(progress.highestUnlockedLevel, 1);
      expect(progress.starsByLevel, isEmpty);

      final settings = repo.loadSettings();
      expect(settings.soundEnabled, isTrue);
      expect(settings.musicEnabled, isTrue);
      expect(settings.vibrationEnabled, isTrue);
      expect(settings.locale, AppLocale.en);
    });

    test('persists and reloads stars, unlocked levels, and settings', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = await ProgressRepository.create();

      await repo.saveProgress(
        highestUnlockedLevel: 4,
        starsByLevel: const {1: 3, 2: 2, 3: 1},
      );
      await repo.saveSettings(
        soundEnabled: false,
        musicEnabled: false,
        vibrationEnabled: true,
        locale: AppLocale.id,
      );

      // Re-create repository to simulate fresh app launch.
      final reloadedRepo = await ProgressRepository.create();
      final progress = reloadedRepo.loadProgress();
      final settings = reloadedRepo.loadSettings();

      expect(progress.highestUnlockedLevel, 4);
      expect(progress.starsByLevel, {1: 3, 2: 2, 3: 1});

      expect(settings.soundEnabled, isFalse);
      expect(settings.musicEnabled, isFalse);
      expect(settings.vibrationEnabled, isTrue);
      expect(settings.locale, AppLocale.id);
    });

    test('recovers safely from corrupted JSON and out-of-range values', () async {
      SharedPreferences.setMockInitialValues({
        ProgressRepository.keyUnlockedLevel: -50,
        ProgressRepository.keyStarsByLevel: '{not valid json!!!',
        ProgressRepository.keyLocale: 'zz-unknown',
      });
      final repo = await ProgressRepository.create();

      final progress = repo.loadProgress();
      expect(progress.highestUnlockedLevel, 1);
      expect(progress.starsByLevel, isEmpty);

      final settings = repo.loadSettings();
      expect(settings.locale, AppLocale.en);
    });

    test('salvages valid stars while discarding corrupt entries and healing unlock', () async {
      SharedPreferences.setMockInitialValues({
        ProgressRepository.keyUnlockedLevel: 1,
        ProgressRepository.keyStarsByLevel:
            '{"1":3,"bad":2,"0":3,"99":3,"2":"three","3":9,"4":0}',
      });
      final repo = await ProgressRepository.create();

      final progress = repo.loadProgress();
      // Level 1 (3 stars) and Level 3 (clamped from 9 -> 3) salvaged;
      // unlocked frontier healed to 4 because Level 3 is completed.
      expect(progress.starsByLevel, {1: 3, 3: 3});
      expect(progress.highestUnlockedLevel, 4);
    });

    test('handles wrong primitive types in SharedPreferences safely', () async {
      SharedPreferences.setMockInitialValues({
        ProgressRepository.keyUnlockedLevel: 'not-an-int',
        ProgressRepository.keyStarsByLevel: 12345,
        ProgressRepository.keySoundEnabled: 'yes',
        ProgressRepository.keyMusicEnabled: 1,
        ProgressRepository.keyVibrationEnabled: 'nope',
        ProgressRepository.keyLocale: 42,
      });
      final repo = await ProgressRepository.create();

      final progress = repo.loadProgress();
      expect(progress.highestUnlockedLevel, 1);
      expect(progress.starsByLevel, isEmpty);

      final settings = repo.loadSettings();
      expect(settings.soundEnabled, isTrue);
      expect(settings.musicEnabled, isTrue);
      expect(settings.vibrationEnabled, isTrue);
      expect(settings.locale, AppLocale.en);
    });

    test('controllers survive simulated app restart and clearAll resets state', () async {
      SharedPreferences.setMockInitialValues({});
      final repo1 = await ProgressRepository.create();

      final progress1 = ProgressController.fromRepository(repo1);
      final settings1 = SettingsController.fromRepository(repo1);

      progress1.recordLevelWin(1, 3);
      progress1.recordLevelWin(2, 2);
      settings1
        ..setSoundEnabled(false)
        ..setVibrationEnabled(false)
        ..setLocale(AppLocale.id);

      // Flush unawaited async SharedPreferences writes.
      await Future<void>.delayed(Duration.zero);

      progress1.dispose();
      settings1.dispose();

      // Session 2: fresh controllers hydrated from storage.
      final repo2 = await ProgressRepository.create();
      final progress2 = ProgressController.fromRepository(repo2);
      final settings2 = SettingsController.fromRepository(repo2);
      addTearDown(progress2.dispose);
      addTearDown(settings2.dispose);

      expect(progress2.latestUnlockedLevel, 3);
      expect(progress2.starsFor(1), 3);
      expect(progress2.starsFor(2), 2);
      expect(settings2.soundEnabled, isFalse);
      expect(settings2.vibrationEnabled, isFalse);
      expect(settings2.locale, AppLocale.id);

      await repo2.clearAll();
      expect(repo2.loadProgress().highestUnlockedLevel, 1);
      expect(repo2.loadProgress().starsByLevel, isEmpty);
      expect(repo2.loadSettings().locale, AppLocale.en);
    });
  });
}
