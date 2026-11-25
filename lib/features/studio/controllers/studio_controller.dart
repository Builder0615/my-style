import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../settings/controllers/provider_settings_controller.dart';
import '../../settings/domain/provider_profile.dart';
import '../domain/generation_gateway.dart';
import '../domain/generation_types.dart';
import '../domain/photo_repository.dart';
import '../domain/result_export_repository.dart';
import '../domain/result_repository.dart';
import '../domain/studio_preferences_repository.dart';

enum PhotoRole { person, outfit, pose }

class StudioController extends GetxController {
  StudioController({
    required this._generationGateway,
    required this._photoRepository,
    required this._resultRepository,
    required this._resultExportRepository,
    required this._preferencesRepository,
    required this._providerSettings,
    required this._logger,
  });

  final GenerationGateway _generationGateway;
  final PhotoRepository _photoRepository;
  final ResultRepository _resultRepository;
  final ResultExportRepository _resultExportRepository;
  final StudioPreferencesRepository _preferencesRepository;
  final ProviderSettingsController _providerSettings;
  final Logger _logger;

  final promptController = TextEditingController();
  final promptFocusNode = FocusNode();
  final currentStep = 0.obs;
  final personPhoto = Rxn<SelectedPhoto>();
  final outfitPhoto = Rxn<SelectedPhoto>();
  final posePhoto = Rxn<SelectedPhoto>();
  final selectedProfileId = RxnString();
  final lastSelectedModelProfileId = RxnString();
  final isGenerating = false.obs;
  final generationProgress = 0.0.obs;
  final result = Rxn<GenerationResult>();
  final savedPath = RxnString();
  final historyRecords = <GeneratedRecord>[].obs;
  final historyPreviews = <String, Uint8List>{}.obs;
  final isHistoryLoading = false.obs;
  final isHistoryResult = false.obs;
  final isExportingResult = false.obs;
  final isSharingResult = false.obs;
  final _historyPreviewLoads = <String>{};
  Timer? _generationProgressTimer;

  static const descriptionStep = 3;
  static const summaryStep = 4;
  static const totalSteps = 5;

  @override
  void onInit() {
    super.onInit();
    unawaited(restoreLastSelectedModel());
  }

  Future<void> restoreLastSelectedModel() async {
    try {
      await _providerSettings.ensureLoaded();
      final previousId = await _preferencesRepository
          .readLastSelectedModelProfileId();
      lastSelectedModelProfileId.value = previousId;
      final available = _readyProfiles;
      if (available.isEmpty) return;
      final previous = _profileById(available, previousId);
      await selectProvider((previous ?? available.first).id);
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Last generation model could not be restored error=${error.runtimeType}',
      );
    }
  }

  List<ProviderProfile> get _readyProfiles => _providerSettings.profiles
      .where((profile) => profile.isReady)
      .toList(growable: false);

  List<ProviderProfile> get availableModels => _readyProfiles;

  List<ProviderProfile> get configuredModels =>
      _providerSettings.profiles.toList(growable: false);

  ProviderProfile? _profileById(List<ProviderProfile> profiles, String? id) {
    if (id == null) return null;
    for (final profile in profiles) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  Future<void> ensureModelSelection() async {
    await _providerSettings.ensureLoaded();
    final selected = selectedProfile;
    if (selected != null && selected.isReady) return;
    final available = _readyProfiles;
    if (available.isEmpty) return;
    final lastId = lastSelectedModelProfileId.value;
    final last = _profileById(available, lastId);
    await selectProvider((last ?? available.first).id);
  }

  ProviderProfile? get selectedProfile {
    final id = selectedProfileId.value;
    if (id == null) return null;
    return _providerSettings.profileById(id);
  }

  Future<void> selectProvider(String? id) async {
    selectedProfileId.value = id;
    if (id == null) return;
    lastSelectedModelProfileId.value = id;
    try {
      await _preferencesRepository.saveLastSelectedModelProfileId(id);
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Last generation model could not be saved error=${error.runtimeType}',
      );
    }
  }

  void goToStep(int step) {
    currentStep.value = step.clamp(0, totalSteps - 1).toInt();
  }

  void nextStep() => goToStep(currentStep.value + 1);

  void previousStep() {
    if (currentStep.value == 0) {
      Get.back<void>();
      return;
    }
    goToStep(currentStep.value - 1);
  }

  SelectedPhoto? photoFor(PhotoRole role) => switch (role) {
    PhotoRole.person => personPhoto.value,
    PhotoRole.outfit => outfitPhoto.value,
    PhotoRole.pose => posePhoto.value,
  };

  Future<void> choosePhoto(PhotoRole role) async {
    final selected = await _photoRepository.choosePhoto();
    if (selected == null) return;
    switch (role) {
      case PhotoRole.person:
        personPhoto.value = selected;
      case PhotoRole.outfit:
        outfitPhoto.value = selected;
      case PhotoRole.pose:
        posePhoto.value = selected;
    }
  }

  void removePhoto(PhotoRole role) {
    switch (role) {
      case PhotoRole.person:
        personPhoto.value = null;
      case PhotoRole.outfit:
        outfitPhoto.value = null;
      case PhotoRole.pose:
        posePhoto.value = null;
    }
  }

  void attachCatalogPhoto(PhotoRole role, SelectedPhoto photo) {
    switch (role) {
      case PhotoRole.person:
        personPhoto.value = photo;
      case PhotoRole.outfit:
        outfitPhoto.value = photo;
      case PhotoRole.pose:
        posePhoto.value = photo;
    }
  }

  void addCatalogOutfitDescription(String description) {
    final trimmed = description.trim();
    if (trimmed.isEmpty) return;

    outfitPhoto.value = null;
    final current = promptController.text.trim();
    if (current.contains(trimmed)) return;
    final base = current.isEmpty ? 'studio_prompt_fallback'.tr : current;
    promptController.text = [
      base,
      '${'studio_menswear_prompt_label'.tr}: $trimmed',
    ].join('\n\n');
  }

  Future<String?> generate() async {
    await ensureModelSelection();
    final profile = selectedProfile;
    if (profile == null || !profile.isReady) {
      _logger.w(
        () => '[StudioController] Generation rejected reason=providerNotReady',
      );
      return 'studio_error_profile'.tr;
    }
    if (personPhoto.value == null) {
      _logger.w(
        () =>
            '[StudioController] Generation rejected reason=personPhotoMissing',
      );
      return 'studio_error_person_required'.tr;
    }
    isGenerating.value = true;
    _startGenerationProgress();
    result.value = null;
    isHistoryResult.value = false;
    savedPath.value = null;
    try {
      final photos = [
        personPhoto.value,
        outfitPhoto.value,
        posePhoto.value,
      ].whereType<SelectedPhoto>().toList(growable: false);
      final generated = await _generationGateway.generate(
        profile: profile,
        prompt: promptController.text.trim().isEmpty
            ? 'studio_prompt_fallback'.tr
            : promptController.text.trim(),
        photos: photos,
      );
      result.value = generated;
      generationProgress.value = 1;
      return null;
    } on ProviderRequestException catch (error) {
      _logger.w(
        () => '[StudioController] Generation failed reason=${error.kind.name}',
      );
      return switch (error.kind) {
        ProviderFailureKind.network => 'studio_error_network'.tr,
        ProviderFailureKind.authentication => 'studio_error_auth'.tr,
        ProviderFailureKind.quota => 'studio_error_quota'.tr,
        ProviderFailureKind.moderation => 'studio_error_moderation'.tr,
        ProviderFailureKind.request => 'studio_error_request'.tr,
        ProviderFailureKind.unsupportedInput => 'studio_error_unsupported'.tr,
      };
    } catch (error) {
      _logger.e(
        () => '[StudioController] Generation failed error=${error.runtimeType}',
      );
      return 'studio_error_request'.tr;
    } finally {
      _generationProgressTimer?.cancel();
      _generationProgressTimer = null;
      isGenerating.value = false;
    }
  }

  void _startGenerationProgress() {
    _generationProgressTimer?.cancel();
    generationProgress.value = 0.03;
    _generationProgressTimer = Timer.periodic(
      const Duration(milliseconds: 650),
      (_) {
        if (!isGenerating.value) return;
        const ceiling = 0.94;
        final gap = ceiling - generationProgress.value;
        if (gap <= 0.001) return;
        generationProgress.value = (generationProgress.value + gap * 0.07)
            .clamp(0.0, ceiling)
            .toDouble();
      },
    );
  }

  Future<void> saveResult(GenerationResult exportImage) async {
    final current = result.value;
    if (current == null || isExportingResult.value) return;
    isExportingResult.value = true;
    try {
      if (savedPath.value == null) {
        savedPath.value = await _resultRepository.save(current);
        unawaited(loadHistory());
      }
      await _resultExportRepository.saveToGallery(exportImage);
      _logger.i(
        () =>
            '[StudioController] Result saved to gallery mimeType=${exportImage.mimeType}',
      );
    } catch (error) {
      _logger.e(
        () =>
            '[StudioController] Saving result failed error=${error.runtimeType}',
      );
      rethrow;
    } finally {
      isExportingResult.value = false;
    }
  }

  Future<bool> shareResult(GenerationResult image) async {
    if (isSharingResult.value) return false;
    isSharingResult.value = true;
    try {
      return await _resultExportRepository.shareImage(image);
    } catch (error) {
      _logger.e(
        () =>
            '[StudioController] Sharing result failed error=${error.runtimeType}',
      );
      rethrow;
    } finally {
      isSharingResult.value = false;
    }
  }

  Future<void> loadHistory() async {
    isHistoryLoading.value = true;
    try {
      historyRecords.assignAll(await _resultRepository.listRecords());
    } catch (error) {
      _logger.e(
        () =>
            '[StudioController] Generation history load failed error=${error.runtimeType}',
      );
    } finally {
      isHistoryLoading.value = false;
    }
  }

  Future<void> loadHistoryPreview(GeneratedRecord record) async {
    if (historyPreviews.containsKey(record.id) ||
        !_historyPreviewLoads.add(record.id)) {
      return;
    }
    try {
      historyPreviews[record.id] = await _resultRepository.readRecord(record);
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Generation preview load failed error=${error.runtimeType}',
      );
    } finally {
      _historyPreviewLoads.remove(record.id);
    }
  }

  Future<void> openHistoryRecord(GeneratedRecord record) async {
    try {
      final bytes = await _resultRepository.readRecord(record);
      result.value = GenerationResult(bytes, mimeType: record.mimeType);
      savedPath.value = record.path;
      isHistoryResult.value = true;
      await Get.toNamed<void>(AppRoutes.studioResult);
    } catch (error) {
      _logger.e(
        () =>
            '[StudioController] Generation history item open failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  Future<void> deleteHistoryRecord(GeneratedRecord record) async {
    await _resultRepository.deleteRecord(record);
    historyPreviews.remove(record.id);
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await _resultRepository.clearRecords();
    historyPreviews.clear();
    historyRecords.clear();
  }

  void usePrompt(String prompt) => promptController.text = prompt;

  @override
  void onClose() {
    _generationProgressTimer?.cancel();
    promptController.dispose();
    promptFocusNode.dispose();
    super.onClose();
  }
}
