import 'package:flutter/material.dart';

abstract interface class AppearanceRepository {
  Future<ThemeMode> loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
  Future<Locale> loadLocale();
  Future<void> saveLocale(Locale locale);
}
