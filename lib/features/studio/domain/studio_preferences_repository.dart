abstract interface class StudioPreferencesRepository {
  Future<String?> readLastSelectedModelProfileId();

  Future<void> saveLastSelectedModelProfileId(String profileId);
}
