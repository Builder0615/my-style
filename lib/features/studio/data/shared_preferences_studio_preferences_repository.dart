import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../settings/domain/model_selection.dart';
import '../domain/studio_preferences_repository.dart';

class SharedPreferencesStudioPreferencesRepository
    implements StudioPreferencesRepository {
  SharedPreferencesStudioPreferencesRepository(this._preferences);

  static const _lastSelectedModelKey = 'studio.last_selected_model.v2';
  static const _legacyLastSelectedModelKey =
      'studio.last_selected_model_profile.v1';

  final SharedPreferences _preferences;

  @override
  Future<ModelSelection?> readLastSelectedModel() async {
    final raw = _preferences.getString(_lastSelectedModelKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final json = jsonDecode(raw);
        if (json is Map<String, dynamic>) {
          return ModelSelection.fromJson(json);
        }
      } on FormatException {
        // Fall through to the legacy profile-only value.
      } on TypeError {
        // Fall through to the legacy profile-only value.
      }
    }
    final legacyProfileId = _preferences.getString(_legacyLastSelectedModelKey);
    if (legacyProfileId == null || legacyProfileId.isEmpty) return null;
    return ModelSelection(profileId: legacyProfileId, modelId: '');
  }

  @override
  Future<void> saveLastSelectedModel(ModelSelection selection) async {
    await _preferences.setString(
      _lastSelectedModelKey,
      jsonEncode(selection.toJson()),
    );
  }
}
