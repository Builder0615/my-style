import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/domain/appearance_repository.dart';

export '../../features/settings/domain/appearance_repository.dart';

class SharedPreferencesAppearanceRepository implements AppearanceRepository {
  SharedPreferencesAppearanceRepository(this._preferences);

  static const _themeKey = 'appearance.themeMode';
  static const _localeKey = 'appearance.locale';

  final SharedPreferences _preferences;

  @override
  Future<ThemeMode> loadThemeMode() async =>
      switch (_preferences.getString(_themeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  @override
  Future<Locale> loadLocale() async =>
      _preferences.getString(_localeKey) == 'en'
      ? const Locale('en', 'US')
      : const Locale('zh', 'CN');

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _preferences.setString(_themeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }

  @override
  Future<void> saveLocale(Locale locale) async {
    await _preferences.setString(
      _localeKey,
      locale.languageCode == 'en' ? 'en' : 'zh',
    );
  }
}
