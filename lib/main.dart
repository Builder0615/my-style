import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app/posewear_bindings.dart';
import 'core/app/posewear_app.dart';
import 'core/app/theme_controller.dart';
import 'core/logging/app_logger.dart';
import 'data/settings/appearance_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await AppLogger.initialize();
  final logger = AppLogger.instance;
  logger.i(() => '[main] My Style startup started.');

  try {
    final preferences = await SharedPreferences.getInstance();
    const secureStorage = FlutterSecureStorage();
    final appearanceRepository = SharedPreferencesAppearanceRepository(
      preferences,
    );
    final themeController = ThemeController(appearanceRepository, logger);
    await themeController.load();
    Get.put<ThemeController>(themeController, permanent: true);
    runApp(
      PoseWearApp(
        initialBinding: PoseWearBindings(
          preferences: preferences,
          secureStorage: secureStorage,
          appearanceRepository: appearanceRepository,
          logger: logger,
        ),
      ),
    );
  } catch (error) {
    logger.f(
      () =>
          '[main] Application initialization failed error=${error.runtimeType}',
    );
    rethrow;
  }
}
