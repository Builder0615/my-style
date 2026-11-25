import 'package:shared_preferences/shared_preferences.dart';

import '../domain/studio_preferences_repository.dart';

class SharedPreferencesStudioPreferencesRepository
    implements StudioPreferencesRepository {
  SharedPreferencesStudioPreferencesRepository(this._preferences);

  static const _lastSelectedModelKey = 'studio.last_selected_model_profile.v1';

  final SharedPreferences _preferences;

  @override
  Future<String?> readLastSelectedModelProfileId() async =>
      _preferences.getString(_lastSelectedModelKey);

  @override
  Future<void> saveLastSelectedModelProfileId(String profileId) async {
    await _preferences.setString(_lastSelectedModelKey, profileId);
  }
}
