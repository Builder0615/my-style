import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../features/settings/domain/appearance_repository.dart';

class ThemeController extends GetxController {
  ThemeController(this._repository, this._logger);

  final AppearanceRepository _repository;
  final Logger _logger;
  final themeMode = ThemeMode.system.obs;
  final locale = const Locale('zh', 'CN').obs;

  Future<void> load() async {
    themeMode.value = await _repository.loadThemeMode();
    locale.value = await _repository.loadLocale();
    _logger.i(
      () =>
          '[ThemeController] Appearance preferences loaded theme=${themeMode.value.name} locale=${locale.value.toLanguageTag()}',
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    await _repository.saveThemeMode(mode);
    Get.changeThemeMode(mode);
    _logger.i(() => '[ThemeController] Theme mode changed mode=${mode.name}');
  }

  Future<void> setLocale(Locale value) async {
    locale.value = value;
    await _repository.saveLocale(value);
    await Get.updateLocale(value);
    _logger.i(
      () => '[ThemeController] Locale changed locale=${value.toLanguageTag()}',
    );
  }
}
