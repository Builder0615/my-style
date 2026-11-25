import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_repository.dart';

class SharedPreferencesCatalogStateRepository
    implements CatalogStateRepository {
  SharedPreferencesCatalogStateRepository(this._preferences);

  static const _favoritesKey = 'catalog.favorites.v1';
  static const _recentKey = 'catalog.recent.v1';

  final SharedPreferences _preferences;

  @override
  Future<Set<String>> loadFavorites() async =>
      _readStringList(_favoritesKey).toSet();

  @override
  Future<List<String>> loadRecentIds() async => _readStringList(_recentKey);

  @override
  Future<void> saveFavorites(Set<String> ids) async {
    await _preferences.setStringList(_favoritesKey, ids.toList()..sort());
  }

  @override
  Future<void> saveRecentIds(List<String> ids) async {
    await _preferences.setStringList(_recentKey, ids.take(50).toList());
  }

  List<String> _readStringList(String key) {
    final direct = _preferences.getStringList(key);
    if (direct != null) return direct;
    final legacyJson = _preferences.getString(key);
    if (legacyJson == null) return const [];
    try {
      return (jsonDecode(legacyJson) as List<Object?>)
          .whereType<String>()
          .toList(growable: false);
    } on Object {
      return const [];
    }
  }
}
