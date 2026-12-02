import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../data/providers/provider_catalog.dart';
import '../domain/model_routing_preferences.dart';
import '../domain/model_routing_repository.dart';
import '../domain/model_selection.dart';
import '../domain/provider_model.dart';
import '../domain/provider_profile.dart';
import '../domain/provider_repository.dart';

class ProviderSettingsController extends GetxController {
  ProviderSettingsController(
    this._repository,
    this._logger, {
    this._modelCatalogRepository,
    this._modelRoutingRepository,
    this._onProfilesChanged,
  });

  final ProviderRepository _repository;
  final Logger _logger;
  final ProviderModelCatalogRepository? _modelCatalogRepository;
  final ModelRoutingRepository? _modelRoutingRepository;
  final Future<void> Function()? _onProfilesChanged;
  final profiles = <ProviderProfile>[].obs;
  final modelOptions = <ProviderModel>[].obs;
  final defaultTextModel = Rxn<ModelSelection>();
  final defaultImageModel = Rxn<ModelSelection>();
  final optimizePromptWithTextModel = false.obs;
  final isLoading = false.obs;
  final isFetchingModels = false.obs;
  final modelFetchError = ''.obs;
  final providerSearchText = ''.obs;
  final providerSearchController = TextEditingController();
  Future<void>? _initialLoad;
  String? _modelOptionsProfileId;

  String? get modelOptionsProfileId => _modelOptionsProfileId;

  List<ProviderModelTarget> get allEnabledModels => [
    for (final profile in profiles)
      for (final model in profile.effectiveEnabledModels)
        ProviderModelTarget(profile: profile, model: model),
  ];

  List<ProviderModelTarget> get enabledImageModels => allEnabledModels
      .where(
        (target) =>
            target.profile.supportsImageGeneration &&
            target.model.supportsImageGeneration,
      )
      .toList(growable: false);

  List<ProviderModelTarget> get enabledTextModels => allEnabledModels
      .where((target) => target.model.supportsTextGeneration)
      .toList(growable: false);

  List<ProviderModelTarget> get readyImageModels => enabledImageModels
      .where((target) => target.profile.hasRequiredConfiguration)
      .toList(growable: false);

  List<ProviderModelTarget> get visionTextModels => enabledTextModels
      .where(
        (target) =>
            target.profile.hasRequiredConfiguration &&
            target.supportsImageInput,
      )
      .toList(growable: false);

  ProviderModelTarget? get defaultTextTarget =>
      _targetFor(defaultTextModel.value);

  ProviderModelTarget? get defaultImageTarget =>
      _targetFor(defaultImageModel.value);

  bool get isPromptOptimizationActive {
    final target = defaultTextTarget;
    return optimizePromptWithTextModel.value &&
        target != null &&
        target.profile.hasRequiredConfiguration &&
        target.supportsTextGeneration &&
        target.supportsImageInput;
  }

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
      await _loadAndReconcileRouting();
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

  Future<void> setDefaultTextModel(ModelSelection? selection) async {
    final target = _targetFor(selection);
    if (selection != null && target?.supportsTextGeneration != true) return;
    defaultTextModel.value = selection;
    if (optimizePromptWithTextModel.value &&
        target?.supportsImageInput != true) {
      optimizePromptWithTextModel.value = false;
    }
    await _saveRouting();
    await _notifyProfilesChanged();
    _logger.i(
      () =>
          '[ProviderSettingsController] Default text model changed provider=${selection?.profileId ?? 'none'} model=${selection?.modelId ?? 'none'}',
    );
  }

  Future<void> setDefaultImageModel(ModelSelection? selection) async {
    final target = _targetFor(selection);
    if (selection != null &&
        (target?.profile.supportsImageGeneration != true ||
            target?.supportsImageGeneration != true)) {
      return;
    }
    defaultImageModel.value = selection;
    await _saveRouting();
    await _notifyProfilesChanged();
    _logger.i(
      () =>
          '[ProviderSettingsController] Default image model changed provider=${selection?.profileId ?? 'none'} model=${selection?.modelId ?? 'none'}',
    );
  }

  Future<void> setPromptOptimizationEnabled(bool enabled) async {
    final target = defaultTextTarget;
    final canEnable =
        target != null &&
        target.profile.hasRequiredConfiguration &&
        target.supportsTextGeneration &&
        target.supportsImageInput;
    optimizePromptWithTextModel.value = enabled && canEnable;
    await _saveRouting();
    await _notifyProfilesChanged();
    _logger.i(
      () =>
          '[ProviderSettingsController] Prompt optimization changed enabled=${optimizePromptWithTextModel.value}',
    );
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
    await _notifyProfilesChanged();
  }

  Future<void> _notifyProfilesChanged() async {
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

  ProviderModelTarget? _targetFor(ModelSelection? selection) {
    if (selection == null) return null;
    for (final target in allEnabledModels) {
      if (target.selection == selection) return target;
    }
    return null;
  }

  Future<void> _loadAndReconcileRouting() async {
    final repository = _modelRoutingRepository;
    if (repository == null) {
      _applyFallbackDefaults();
      return;
    }
    final preferences = await repository.load();
    defaultTextModel.value = _validTextSelection(preferences.defaultTextModel);
    defaultImageModel.value = _validImageSelection(
      preferences.defaultImageModel,
    );
    optimizePromptWithTextModel.value = preferences.optimizePromptWithTextModel;
    _applyFallbackDefaults();
    final reconciled = ModelRoutingPreferences(
      defaultTextModel: defaultTextModel.value,
      defaultImageModel: defaultImageModel.value,
      optimizePromptWithTextModel: optimizePromptWithTextModel.value,
    );
    if (reconciled != preferences) {
      await repository.save(reconciled);
    }
  }

  void _applyFallbackDefaults() {
    final readyImageTarget = readyImageModels.isEmpty
        ? null
        : readyImageModels.first;
    defaultImageModel.value =
        _validImageSelection(defaultImageModel.value) ??
        readyImageTarget?.selection ??
        (enabledImageModels.isEmpty
            ? null
            : enabledImageModels.first.selection);
    final textModels = enabledTextModels;
    final readyTextModels = textModels
        .where((target) => target.profile.hasRequiredConfiguration)
        .toList(growable: false);
    final selectableTextModels = readyTextModels.isEmpty
        ? textModels
        : readyTextModels;
    final imageAwareTextModels = selectableTextModels
        .where(
          (target) =>
              target.profile.hasRequiredConfiguration &&
              target.supportsImageInput,
        )
        .toList(growable: false);
    final preferredText = optimizePromptWithTextModel.value
        ? (imageAwareTextModels.isEmpty ? null : imageAwareTextModels.first)
        : (selectableTextModels.isEmpty ? null : selectableTextModels.first);
    defaultTextModel.value =
        _validTextSelection(defaultTextModel.value) ??
        preferredText?.selection ??
        (selectableTextModels.isEmpty
            ? null
            : selectableTextModels.first.selection);
    final activeTextTarget = defaultTextTarget;
    if (optimizePromptWithTextModel.value &&
        (activeTextTarget == null ||
            !activeTextTarget.profile.hasRequiredConfiguration ||
            !activeTextTarget.supportsImageInput)) {
      optimizePromptWithTextModel.value = false;
    }
  }

  ModelSelection? _validImageSelection(ModelSelection? selection) {
    final target = _targetFor(selection);
    if (target == null ||
        !target.profile.supportsImageGeneration ||
        !target.model.supportsImageGeneration) {
      return null;
    }
    return target.selection;
  }

  ModelSelection? _validTextSelection(ModelSelection? selection) {
    final target = _targetFor(selection);
    if (target == null || !target.model.supportsTextGeneration) return null;
    return target.selection;
  }

  Future<void> _saveRouting() async {
    final repository = _modelRoutingRepository;
    if (repository == null) return;
    await repository.save(
      ModelRoutingPreferences(
        defaultTextModel: defaultTextModel.value,
        defaultImageModel: defaultImageModel.value,
        optimizePromptWithTextModel: optimizePromptWithTextModel.value,
      ),
    );
  }

  @override
  void onClose() {
    providerSearchController.dispose();
    super.onClose();
  }
}
