import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../data/providers/provider_catalog.dart';
import '../domain/provider_model.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_repository.dart';

class ProviderSettingsController extends GetxController {
  ProviderSettingsController(
    this._repository,
    this._logger, {
    this._modelCatalogRepository,
    this._onProfilesChanged,
  });

  final ProviderRepository _repository;
  final Logger _logger;
  final ProviderModelCatalogRepository? _modelCatalogRepository;
  final Future<void> Function()? _onProfilesChanged;
  final profiles = <ProviderProfile>[].obs;
  final modelOptions = <ProviderModel>[].obs;
  final isLoading = false.obs;
  final isFetchingModels = false.obs;
  final modelFetchError = ''.obs;
  final providerSearchText = ''.obs;
  final providerSearchController = TextEditingController();
  Future<void>? _initialLoad;
  String? _modelOptionsProfileId;

  String? get modelOptionsProfileId => _modelOptionsProfileId;

  List<ProviderPreset> get filteredPresets {
    final query = providerSearchText.value.trim().toLowerCase();
    return ProviderCatalog.presets
        .where((preset) {
          final matchesQuery =
              query.isEmpty ||
              preset.nameZh.toLowerCase().contains(query) ||
              preset.nameEn.toLowerCase().contains(query) ||
              preset.id.toLowerCase().contains(query);
          return matchesQuery;
        })
        .toList(growable: false);
  }

  void updateProviderSearch(String value) {
    providerSearchText.value = value;
    if (providerSearchController.text != value) {
      providerSearchController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(ensureLoaded());
  }

  Future<void> ensureLoaded() => _initialLoad ??= load();

  Future<void> load() async {
    isLoading.value = true;
    try {
      final loadedProfiles = await _repository.loadProfiles();
      profiles.assignAll(loadedProfiles);
      _logger.d(
        () =>
            '[ProviderSettingsController] Provider profiles loaded count=${loadedProfiles.length}',
      );
    } catch (error) {
      _logger.e(
        () =>
            '[ProviderSettingsController] Provider profiles load failed error=${error.runtimeType}',
      );
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<ProviderAddResult> addPreset(ProviderPreset preset) async {
    try {
      final result = await _repository.addProfile(preset.createProfile());
      await _reloadAndNotify();
      _logger.i(
        () =>
            '[ProviderSettingsController] Provider preset selected provider=${preset.id} added=${result.wasAdded}',
      );
      return result;
    } catch (error) {
      _logger.e(
        () =>
            '[ProviderSettingsController] Adding provider preset failed provider=${preset.id} error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  Future<ProviderProfile> addCustomEndpoint(String baseUrl) async {
    try {
      final profile = await _repository.createCustomProfile(baseUrl: baseUrl);
      await _reloadAndNotify();
      _logger.i(
        () => '[ProviderSettingsController] Custom provider endpoint saved.',
      );
      return profileById(profile.id)!;
    } catch (error) {
      _logger.w(
        () =>
            '[ProviderSettingsController] Saving custom provider endpoint failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  ProviderProfile? profileById(String id) {
    for (final profile in profiles) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  Future<ProviderProfile?> saveProfile(
    ProviderProfile profile, {
    required String apiKey,
  }) async {
    try {
      final updated = await _repository.saveProfile(profile, apiKey: apiKey);
      await _reloadAndNotify();
      _logger.i(
        () =>
            '[ProviderSettingsController] Provider profile saved provider=${profile.providerId} hasApiKey=${updated.hasApiKey}',
      );
      return updated;
    } catch (error) {
      _logger.e(
        () =>
            '[ProviderSettingsController] Provider profile save failed provider=${profile.providerId} error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  Future<void> deleteProfile(ProviderProfile profile) async {
    try {
      await _repository.deleteProfile(profile);
      await _reloadAndNotify();
      _logger.i(
        () =>
            '[ProviderSettingsController] Provider profile deleted provider=${profile.providerId}',
      );
    } catch (error) {
      _logger.e(
        () =>
            '[ProviderSettingsController] Provider profile delete failed provider=${profile.providerId} error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  Future<void> fetchAvailableModels(
    ProviderProfile profile, {
    String apiKey = '',
  }) async {
    final repository = _modelCatalogRepository;
    if (repository == null) {
      modelFetchError.value = 'provider_model_list_unavailable';
      return;
    }
    if (_modelOptionsProfileId != profile.id) {
      _modelOptionsProfileId = profile.id;
      modelOptions.clear();
    }
    modelFetchError.value = '';
    isFetchingModels.value = true;
    try {
      final credential = apiKey.trim().isNotEmpty
          ? apiKey.trim()
          : await _repository.readApiKey(profile) ?? '';
      if (credential.isEmpty) {
        modelFetchError.value = 'provider_model_key_required';
        return;
      }
      final models = await repository.fetchModels(
        providerId: profile.providerId,
        baseUrl: profile.baseUrl,
        apiKey: credential,
      );
      final visibleModels = models.toList();
      visibleModels.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      modelOptions.assignAll(visibleModels);
      final imageModels = visibleModels.where(
        (model) => model.supportsImageGeneration,
      );
      _logger.i(
        () =>
            '[ProviderSettingsController] Provider models ready provider=${profile.providerId} listed=${visibleModels.length} imageCapable=${imageModels.length}',
      );
      if (visibleModels.isEmpty) {
        modelFetchError.value = 'provider_model_list_empty';
      } else if (profile.supportsImageGeneration && imageModels.isEmpty) {
        modelFetchError.value = 'provider_model_no_image_results';
      }
    } on ProviderModelCatalogException catch (error) {
      modelFetchError.value = switch (error.failure) {
        ProviderModelCatalogFailure.unsupported =>
          'provider_model_list_unsupported',
        ProviderModelCatalogFailure.missingCredential =>
          'provider_model_key_required',
        ProviderModelCatalogFailure.unauthorized => 'provider_model_auth_error',
        ProviderModelCatalogFailure.network => 'provider_model_network_error',
        ProviderModelCatalogFailure.invalidResponse =>
          'provider_model_invalid_response',
        ProviderModelCatalogFailure.request => 'provider_model_fetch_error',
      };
      _logger.w(
        () =>
            '[ProviderSettingsController] Provider model lookup failed provider=${profile.providerId} reason=${error.failure.name}',
      );
    } on Object catch (error) {
      modelFetchError.value = 'provider_model_fetch_error';
      _logger.e(
        () =>
            '[ProviderSettingsController] Provider model lookup failed provider=${profile.providerId} error=${error.runtimeType}',
      );
    } finally {
      isFetchingModels.value = false;
    }
  }

  List<ProviderModel> modelOptionsFor(String profileId) =>
      _modelOptionsProfileId == profileId
      ? modelOptions.toList(growable: false)
      : const [];

  Future<void> _reloadAndNotify() async {
    await load();
    final notify = _onProfilesChanged;
    if (notify == null) return;
    try {
      await notify();
    } catch (error) {
      _logger.w(
        () =>
            '[ProviderSettingsController] Provider change listener failed error=${error.runtimeType}',
      );
    }
  }

  @override
  void onClose() {
    providerSearchController.dispose();
    super.onClose();
  }
}
