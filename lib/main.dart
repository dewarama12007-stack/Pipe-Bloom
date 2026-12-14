import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pipe_bloom/app.dart';
import 'package:pipe_bloom/core/state/progress_controller.dart';
import 'package:pipe_bloom/core/state/settings_controller.dart';
import 'package:pipe_bloom/core/storage/progress_repository.dart';
import 'package:pipe_bloom/core/theme/app_colors.dart';

/// Entry point for the Pipe Bloom application.
///
/// Hydrates persisted player progress and settings from local storage before
/// rendering the first frame so unlocked levels and language appear instantly.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fully offline app (no INTERNET permission in release): disable runtime font
  // downloads so google_fonts never triggers SocketException noise.
  GoogleFonts.config.allowRuntimeFetching = false;

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  SettingsController settingsController;
  ProgressController progressController;
  try {
    final repository = await ProgressRepository.create();
    settingsController = SettingsController.fromRepository(repository);
    progressController = ProgressController.fromRepository(repository);
  } on Object {
    settingsController = SettingsController();
    progressController = ProgressController();
  }

  runApp(
    PipeBloomApp(
      settingsController: settingsController,
      progressController: progressController,
    ),
  );
}
