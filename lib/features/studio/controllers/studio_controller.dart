import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../settings/controllers/provider_settings_controller.dart';
import '../../settings/domain/model_selection.dart';
import '../../settings/domain/provider_profile.dart';
import '../domain/background_removal_service.dart';
import '../domain/generation_gateway.dart';
import '../domain/generation_types.dart';
import '../domain/photo_repository.dart';
import '../domain/prompt_optimization_gateway.dart';
import '../domain/result_export_repository.dart';
import '../domain/studio_preferences_repository.dart';

enum PhotoRole { person, outfit, pose }

class StudioController extends GetxController {
  StudioController({
    required this._generationGateway,
    required this._photoRepository,
    required this._resultExportRepository,
    required this._preferencesRepository,
    required this._providerSettings,
    required this._logger,
    this._promptOptimizationGateway,
    this._backgroundRemovalService,
  });

  final GenerationGateway _generationGateway;
  final PhotoRepository _photoRepository;
  final ResultExportRepository _resultExportRepository;
  final StudioPreferencesRepository _preferencesRepository;
  final ProviderSettingsController _providerSettings;
  final Logger _logger;
  final PromptOptimizationGateway? _promptOptimizationGateway;
  final BackgroundRemovalService? _backgroundRemovalService;

  final promptController = TextEditingController();
  final promptFocusNode = FocusNode();
  final currentStep = 0.obs;
  final personPhoto = Rxn<SelectedPhoto>();
  final outfitPhoto = Rxn<SelectedPhoto>();
  final posePhoto = Rxn<SelectedPhoto>();
  final selectedModel = Rxn<ModelSelection>();
  final lastSelectedModel = Rxn<ModelSelection>();
  final isGenerating = false.obs;
  final generationProgress = 0.0.obs;
  final result = Rxn<GenerationResult>();
  final isExportingResult = false.obs;
  final isSharingResult = false.obs;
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
      final previous = await _preferencesRepository.readLastSelectedModel();
      lastSelectedModel.value = _validSelection(previous);
      final available = _readyModels;
      if (available.isEmpty) return;
      final preferred =
          _targetForSelection(lastSelectedModel.value) ??
          _providerSettings.defaultImageTarget ??
          available.first;
      await selectModel(preferred.selection);
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Last generation model could not be restored error=${error.runtimeType}',
      );
    }
  }

  List<ProviderModelTarget> get _readyModels => _providerSettings
      .enabledImageModels
      .where(
        (target) =>
            target.profile.hasRequiredConfiguration &&
            target.supportsImageGeneration,
      )
      .toList(growable: false);

  List<ProviderModelTarget> get availableModels => _readyModels;

  List<ProviderProfile> get configuredModels =>
      _providerSettings.profiles.toList(growable: false);

  ProviderModelTarget? _targetForSelection(ModelSelection? selection) {
    if (selection == null) return null;
    for (final target in _readyModels) {
      if (target.selection == selection) return target;
    }
    return null;
  }

  ModelSelection? _validSelection(ModelSelection? selection) {
    if (selection == null) return null;
    for (final target in _providerSettings.allEnabledModels) {
      if (target.selection == selection) return target.selection;
    }
    return null;
  }

  Future<void> ensureModelSelection() async {
    await _providerSettings.ensureLoaded();
    final selected = selectedTarget;
    if (selected != null && selected.profile.hasRequiredConfiguration) return;
    final available = _readyModels;
    if (available.isEmpty) return;
    final last = _targetForSelection(lastSelectedModel.value);
    final preferred =
        last ?? _providerSettings.defaultImageTarget ?? available.first;
    await selectModel(preferred.selection);
  }

  ProviderModelTarget? get selectedTarget =>
      _targetForSelection(selectedModel.value);

  ProviderProfile? get selectedProfile => selectedTarget?.generationProfile;

  Future<void> selectModel(ModelSelection? selection) async {
    final target = _targetForSelection(selection);
    selectedModel.value = target?.selection;
    if (target == null) return;
    lastSelectedModel.value = target.selection;
    try {
      await _preferencesRepository.saveLastSelectedModel(target.selection);
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Last generation model could not be saved error=${error.runtimeType}',
      );
    }
  }

  Future<void> selectProvider(String? profileId) async {
    if (profileId == null) {
      await selectModel(null);
      return;
    }
    final candidates = _readyModels
        .where((target) => target.profile.id == profileId)
        .toList(growable: false);
    if (candidates.isEmpty) return;
    final preferred =
        _providerSettings.defaultImageTarget?.profile.id == profileId
        ? _providerSettings.defaultImageTarget!
        : candidates.first;
    await selectModel(preferred.selection);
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
    final target = selectedTarget;
    final profile = target?.generationProfile;
    if (target == null ||
        profile == null ||
        !profile.hasRequiredConfiguration) {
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
    try {
      final userPrompt = promptController.text.trim();
      final shouldRemoveBackground = _shouldRemoveGeneratedBackground(
        userPrompt,
      );
      final photos = [
        personPhoto.value,
        outfitPhoto.value,
        posePhoto.value,
      ].whereType<SelectedPhoto>().toList(growable: false);
      final basePrompt = _buildGenerationPrompt(
        userPrompt.isEmpty ? 'studio_prompt_fallback'.tr : userPrompt,
      );
      final prompt = await _optimizePrompt(
        basePrompt: basePrompt,
        photos: photos,
      );
      final generated = await _generationGateway.generate(
        profile: profile,
        prompt: prompt,
        photos: photos,
      );
      result.value = shouldRemoveBackground
          ? await _removeGeneratedBackground(generated)
          : generated;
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

  bool _shouldRemoveGeneratedBackground(String userPrompt) {
    final prompt = userPrompt.trim().toLowerCase();
    if (prompt.isEmpty) return true;

    final asksForTransparency =
        prompt.contains('透明') ||
        prompt.contains('alpha') ||
        prompt.contains('transparent') ||
        prompt.contains('no background') ||
        prompt.contains('without background');
    if (asksForTransparency) return false;

    final requestsCustomBackground =
        RegExp(r'(背景|场景|环境|布景|棚拍|影棚|户外|室内|街头|街道|海边|森林|房间|卧室|浴室|草地|城市|夜景|摄影棚)')
            .hasMatch(prompt) ||
        RegExp(
          r'\b(background|backdrop|scene|environment|studio|street|beach|forest|room|interior|outdoor|outdoors|city|landscape|setting)\b',
        ).hasMatch(prompt);
    return !requestsCustomBackground;
  }

  Future<GenerationResult> _removeGeneratedBackground(
    GenerationResult generated,
  ) async {
    final service = _backgroundRemovalService;
    if (service == null) return generated;
    try {
      final bytes = await service.removeBackground(
        generated.bytes,
        mimeType: generated.mimeType,
      );
      _logger.i(() => '[StudioController] Try-on background removed locally');
      return GenerationResult(bytes, mimeType: 'image/png');
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Try-on background removal fell back error=${error.runtimeType}',
      );
      return generated;
    }
  }

  Future<String> _optimizePrompt({
    required String basePrompt,
    required List<SelectedPhoto> photos,
  }) async {
    final optimizer = _promptOptimizationGateway;
    final textTarget = _providerSettings.defaultTextTarget;
    if (optimizer == null ||
        !_providerSettings.isPromptOptimizationActive ||
        textTarget == null ||
        !textTarget.supportsImageInput ||
        photos.isEmpty) {
      return basePrompt;
    }
    final roles = <String>[
      if (personPhoto.value != null) 'person identity',
      if (outfitPhoto.value != null) 'outfit',
      if (posePhoto.value != null) 'pose',
    ];
    try {
      final optimized = await optimizer.optimizePrompt(
        textProfile: textTarget.profile.copyWith(
          model: textTarget.model.id,
          modelCapabilities: textTarget.model.capabilities.toList(
            growable: false,
          ),
        ),
        basePrompt: basePrompt,
        photos: photos,
        photoRoles: roles,
      );
      _logger.i(
        () =>
            '[StudioController] Prompt optimized textProvider=${textTarget.profile.providerId}',
      );
      return optimized;
    } on ProviderRequestException catch (error) {
      _logger.w(
        () =>
            '[StudioController] Prompt optimization fell back reason=${error.kind.name}',
      );
      return basePrompt;
    } catch (error) {
      _logger.w(
        () =>
            '[StudioController] Prompt optimization fell back error=${error.runtimeType}',
      );
      return basePrompt;
    }
  }

  String _buildGenerationPrompt(String userPrompt) {
    final referenceLines = <String>[];
    var imageIndex = 1;
    if (personPhoto.value != null) {
      referenceLines.add(
        'Image ${imageIndex++} is the person reference. Preserve the exact '
        'facial identity, face shape, eyes, nose, mouth, skin tone, hair, age '
        'and body proportions. Do not swap, average or beautify the face into '
        'another person.',
      );
    }
    if (outfitPhoto.value != null) {
      referenceLines.add(
        'Image ${imageIndex++} is the outfit reference. Preserve its '
        'silhouette, neckline, sleeves, length, colors, material, pattern and '
        'visible construction. Do not invent a different garment or add '
        'unrequested accessories.',
      );
    }
    if (posePhoto.value != null) {
      referenceLines.add(
        'Image ${imageIndex++} is the pose reference. Match its body '
        'orientation, torso angle, shoulder line, limb placement, hand and '
        'foot positions, head direction and camera perspective as closely as '
        'the target composition allows.',
      );
    }

    return [
      userPrompt,
      'Reference roles and output contract:',
      ...referenceLines,
      'Produce one coherent photorealistic try-on image with one person only. '
          'Apply the selected outfit to the person in the selected pose while '
          'keeping the identity unmistakably recognizable. Preserve realistic '
          'anatomy and clothing fit at contact points. Use one continuous '
          'scene, not a collage, grid, split image or multiple candidates.',
      'Show the complete subject requested by the composition, including the '
          'full head and, for a full-body pose, the feet. Do not crop, '
          'duplicate, occlude with text, or replace the requested pose with a '
          'generic standing pose. Keep lighting and shadows consistent, with '
          'no extra people or unsolicited objects.',
      'Background rule: if the user prompt above explicitly requests another '
          'background or environment, follow that request and keep it '
          'consistent with the subject lighting. Otherwise, output a fully '
          'transparent background with a real alpha channel by default. Do not '
          'substitute a white or gray backdrop, scenery, floor, props, colored '
          'panels or decorative texture unless requested above.',
    ].join('\n\n');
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
    if (result.value == null || isExportingResult.value) return;
    isExportingResult.value = true;
    try {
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

  void usePrompt(String prompt) => promptController.text = prompt;

  @override
  void onClose() {
    _generationProgressTimer?.cancel();
    promptController.dispose();
    promptFocusNode.dispose();
    super.onClose();
  }
}
