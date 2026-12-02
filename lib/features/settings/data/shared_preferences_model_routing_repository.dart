import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/model_routing_preferences.dart';
import '../domain/model_routing_repository.dart';

class SharedPreferencesModelRoutingRepository
    implements ModelRoutingRepository {
  SharedPreferencesModelRoutingRepository(this._preferences);

  static const _key = 'models.routing.preferences.v1';

  final SharedPreferences _preferences;

  @override
  Future<ModelRoutingPreferences> load() async {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) {
      return const ModelRoutingPreferences();
    }
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) {
        return const ModelRoutingPreferences();
      }
      return ModelRoutingPreferences.fromJson(json);
    } on FormatException {
      return const ModelRoutingPreferences();
    } on TypeError {
      return const ModelRoutingPreferences();
    }
  }

  @override
  Future<void> save(ModelRoutingPreferences preferences) async {
    await _preferences.setString(_key, jsonEncode(preferences.toJson()));
  }
}
