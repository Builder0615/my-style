import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/domain/provider_profile.dart';
import '../../features/settings/domain/provider_repository.dart';

export '../../features/settings/domain/provider_repository.dart';

class LocalProviderRepository implements ProviderRepository {
  LocalProviderRepository({
    required this._preferences,
    required this._secureStorage,
  });

  static const _profilesKey = 'providers.profiles.v1';
  final SharedPreferences _preferences;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<List<ProviderProfile>> loadProfiles() async {
    final raw = _preferences.getString(_profilesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final values = jsonDecode(raw) as List<Object?>;
      return values
          .whereType<Map<String, Object?>>()
          .map(ProviderProfile.fromJson)
          .toList(growable: false);
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  Future<ProviderAddResult> addProfile(ProviderProfile profile) async {
    final profiles = (await loadProfiles()).toList();
    final endpoint = _normalizeEndpoint(profile.baseUrl);
    final existing = profiles.where(
      (existingProfile) =>
          existingProfile.providerId == profile.providerId &&
          _normalizeEndpoint(existingProfile.baseUrl) == endpoint,
    );
    if (existing.isNotEmpty) {
      return ProviderAddResult(profile: existing.first, wasAdded: false);
    }
    profiles.add(profile);
    await _saveProfiles(profiles);
    return ProviderAddResult(profile: profile, wasAdded: true);
  }

  @override
  Future<ProviderProfile> saveProfile(
    ProviderProfile profile, {
    required String apiKey,
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isNotEmpty) {
      await _secureStorage.write(
        key: _credentialKey(profile.id),
        value: trimmedKey,
      );
    }
    final updated = profile.copyWith(
      baseUrl: profile.baseUrl.trim().replaceAll(RegExp(r'/+$'), ''),
      model: profile.model.trim(),
      region: profile.region.trim(),
      hasApiKey: trimmedKey.isNotEmpty || profile.hasApiKey,
    );
    final profiles = (await loadProfiles()).toList();
    final existingIndex = profiles.indexWhere((item) => item.id == profile.id);
    if (existingIndex == -1) {
      profiles.add(updated);
    } else {
      profiles[existingIndex] = updated;
    }
    await _saveProfiles(profiles);
    return updated;
  }

  @override
  Future<void> deleteProfile(ProviderProfile profile) async {
    await _secureStorage.delete(key: _credentialKey(profile.id));
    final profiles = (await loadProfiles())
        .where((item) => item.id != profile.id)
        .toList(growable: false);
    await _saveProfiles(profiles);
  }

  @override
  Future<String?> readApiKey(ProviderProfile profile) =>
      _secureStorage.read(key: _credentialKey(profile.id));

  @override
  Future<ProviderProfile> createCustomProfile({required String baseUrl}) async {
    final normalized = _normalizeEndpoint(baseUrl);
    final profiles = (await loadProfiles()).toList();
    final exists = profiles.any(
      (profile) =>
          profile.providerId == 'openai-compatible' &&
          _normalizeEndpoint(profile.baseUrl) == normalized,
    );
    if (exists) {
      return profiles.firstWhere(
        (profile) =>
            profile.providerId == 'openai-compatible' &&
            _normalizeEndpoint(profile.baseUrl) == normalized,
      );
    }
    final encodedEndpoint = base64Url.encode(utf8.encode(normalized));
    final profile = ProviderProfile(
      id: 'custom:$encodedEndpoint',
      providerId: 'openai-compatible',
      name: 'OpenAI Compatible',
      baseUrl: normalized,
      protocol: 'OpenAI-compatible Images API',
      model: '',
      hasApiKey: false,
      isCustom: true,
      supportsImageGeneration: true,
    );
    profiles.add(profile);
    await _saveProfiles(profiles);
    return profile;
  }

  Future<void> _saveProfiles(List<ProviderProfile> profiles) async {
    final value = jsonEncode(profiles.map((item) => item.toJson()).toList());
    await _preferences.setString(_profilesKey, value);
  }

  String _credentialKey(String profileId) => 'posewear.provider.$profileId';

  String _normalizeEndpoint(String value) =>
      _normalizedUri(value)?.toString() ??
      value.trim().replaceAll(RegExp(r'/+$'), '');

  Uri? _normalizedUri(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority) return null;
    final path = uri.path.replaceAll(RegExp(r'/+$'), '');
    return uri.replace(
      scheme: uri.scheme.toLowerCase(),
      host: uri.host.toLowerCase(),
      path: path,
    );
  }
}
