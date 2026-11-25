import 'provider_profile.dart';

class ProviderAddResult {
  const ProviderAddResult({required this.profile, required this.wasAdded});

  final ProviderProfile profile;
  final bool wasAdded;
}

abstract interface class ProviderRepository {
  Future<List<ProviderProfile>> loadProfiles();
  Future<ProviderAddResult> addProfile(ProviderProfile profile);
  Future<ProviderProfile> saveProfile(
    ProviderProfile profile, {
    required String apiKey,
  });
  Future<void> deleteProfile(ProviderProfile profile);
  Future<String?> readApiKey(ProviderProfile profile);
  Future<ProviderProfile> createCustomProfile({required String baseUrl});
}
