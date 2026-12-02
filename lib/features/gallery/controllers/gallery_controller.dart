import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../settings/controllers/provider_settings_controller.dart';
import '../../settings/domain/provider_profile.dart';
import '../../settings/domain/provider_repository.dart';
import '../../studio/controllers/studio_controller.dart';
import '../../studio/domain/background_removal_service.dart';
import '../../studio/domain/generation_gateway.dart';
import '../../studio/domain/generation_types.dart';
import '../../studio/domain/prompt_optimization_gateway.dart';
import '../domain/catalog_asset.dart';
import '../domain/catalog_repository.dart';
import '../domain/library_filter.dart';

class GalleryController extends GetxController {
  factory GalleryController({
    required CatalogRepository catalogRepository,
    required ProviderRepository providerRepository,
    required GenerationGateway generationGateway,
    required Logger logger,
    ProviderSettingsController? providerSettings,
    PromptOptimizationGateway? promptOptimizationGateway,
    BackgroundRemovalService? backgroundRemovalService,
  }) => GalleryController._(
    catalogRepository,
    providerRepository,
    generationGateway,
    logger,
    providerSettings,
    promptOptimizationGateway,
    backgroundRemovalService,
  );

  GalleryController._(
    this._catalogRepository,
    this._providerRepository,
    this._generationGateway,
    this._logger,
    this._providerSettings,
    this._promptOptimizationGateway,
    this._backgroundRemovalService,
  );

  static const pageSize = 60;

  final CatalogRepository _catalogRepository;
  final ProviderRepository _providerRepository;
  final GenerationGateway _generationGateway;
  final Logger _logger;
  final ProviderSettingsController? _providerSettings;
  final PromptOptimizationGateway? _promptOptimizationGateway;
  final BackgroundRemovalService? _backgroundRemovalService;
  final _imageRequests = <String, Future<Uint8List>>{};
  Future<void>? _catalogLoad;
  bool _openInspirationAfterCurrent = false;

  final assets = <CatalogAsset>[].obs;
  final selectedCategory = GalleryCategory.pose.obs;
  final selectedPoseRender = PoseRenderFilter.model.obs;
  final selectedPoseLine = RxnString();
  final selectedPoseCategory = RxnString();
  final selectedPoseAngle = RxnString();
  final selectedOutfitGender = Rxn<CatalogGender>();
  final selectedOutfitCategories = <OutfitCategoryFilter>{}.obs;
  final selectedPortraitSection = RxnString();
  final selectedPortraitHairLength = RxnString();
  final selectedPortraitHairStyle = RxnString();
  final showPopularPortraitsOnly = false.obs;
  final libraryVisibleLimits = <String, int>{
    'pose': pageSize,
    'outfit': pageSize,
    'portrait': pageSize,
  }.obs;
  final selectedAngleIndices = <String, int>{}.obs;
  final searchText = ''.obs;
  final studioCatalogSearchText = ''.obs;
  final isLoading = false.obs;
  final hasLoaded = false.obs;
  final showAdultContent = false.obs;
  final visibleLimit = pageSize.obs;
  final lastError = ''.obs;
  final isInspirationLoading = false.obs;
  final inspirationProgress = 0.0.obs;
  final hasReadyInspirationProvider = false.obs;
  final hasConfiguredInspirationProviders = false.obs;
  final inspirationResult = Rxn<GenerationResult>();
  final inspirationResults = <GenerationResult?>[].obs;
  final inspirationProgresses = <double>[].obs;
  final inspirationErrors = <String>[].obs;
  final inspirationReferences = <CatalogAsset>[].obs;
  final inspirationReferenceSets = <List<CatalogAsset>>[].obs;
  final inspirationIndex = 0.obs;
  final inspirationSetVersion = 0.obs;
  final inspirationError = ''.obs;
  final searchController = TextEditingController();
  final studioCatalogSearchController = TextEditingController();
  Timer? _inspirationProgressTimer;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadInitial());
  }

  Future<void> loadInitial() async {
    await _loadCatalog();
    unawaited(openInspiration());
  }

  Future<void> ensureCatalogLoaded() => _loadCatalog();

  Future<void> handleProviderConfigurationChanged() async {
    final profiles = await _loadProviderProfiles();
    final configured = profiles.isNotEmpty;
    final ready =
        _providerSettings?.readyImageModels.isNotEmpty ??
        profiles.any((profile) => profile.isReady);
    hasConfiguredInspirationProviders.value = configured;
    hasReadyInspirationProvider.value = ready;
    if (!ready) {
      if (inspirationResult.value == null) inspirationError.value = '';
      _logger.i(
        () =>
            '[GalleryController] Provider state updated configured=$configured ready=false',
      );
      return;
    }
    if (inspirationResult.value == null || inspirationError.value.isNotEmpty) {
      if (isInspirationLoading.value) {
        _openInspirationAfterCurrent = true;
      } else {
        unawaited(openInspiration());
      }
    }
    _logger.i(
      () =>
          '[GalleryController] Provider state updated configured=$configured ready=true',
    );
  }

  Future<List<ProviderProfile>> _loadProviderProfiles() async {
    final settings = _providerSettings;
    if (settings == null) return _providerRepository.loadProfiles();
    await settings.ensureLoaded();
    return settings.profiles.toList(growable: false);
  }

  Future<ProviderProfile?> _resolveInspirationImageProfile() async {
    final settings = _providerSettings;
    if (settings != null) {
      await settings.ensureLoaded();
      final defaultTarget = settings.defaultImageTarget;
      final target =
          defaultTarget != null &&
              defaultTarget.profile.hasRequiredConfiguration &&
              defaultTarget.supportsImageGeneration
          ? defaultTarget
          : settings.readyImageModels.isEmpty
          ? null
          : settings.readyImageModels.first;
      return target?.generationProfile;
    }
    final profiles = await _providerRepository.loadProfiles();
    for (final profile in profiles) {
      if (profile.isReady) return profile;
    }
    return null;
  }

  Future<void> _loadCatalog({bool force = false}) {
    if (hasLoaded.value && !force) return Future<void>.value();
    final pending = _catalogLoad;
    if (pending != null) return pending;
    final task = _performCatalogLoad();
    _catalogLoad = task;
    return task.whenComplete(() => _catalogLoad = null);
  }

  Future<void> _performCatalogLoad() async {
    isLoading.value = true;
    lastError.value = '';
    try {
      final items = await _catalogRepository.fetchAssets();
      assets.assignAll(items);
      hasLoaded.value = true;
      final poseItems = items
          .where((asset) => asset.category == GalleryCategory.pose)
          .toList(growable: false);
      final visiblePoseItems = poseItems
          .where((asset) => !asset.isAdult)
          .toList(growable: false);
      final poseAngleCount = poseItems.fold<int>(
        0,
        (total, asset) => total + asset.angles.length,
      );
      final visiblePoseAngleCount = visiblePoseItems.fold<int>(
        0,
        (total, asset) => total + asset.angles.length,
      );
      _logger.i(
        () =>
            '[GalleryController] Catalog loaded assets=${items.length} poseGroups=${poseItems.length} poseVisible=${visiblePoseItems.length} poseAngleImages=$poseAngleCount poseVisibleAngleImages=$visiblePoseAngleCount',
      );
    } catch (error) {
      lastError.value = 'gallery_load_error'.tr;
      _logger.w(
        () =>
            '[GalleryController] Catalog load failed error=${error.runtimeType}',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retryLoad() async => _loadCatalog(force: true);

  Future<void> openInspiration() async {
    if (isInspirationLoading.value) {
      _openInspirationAfterCurrent = true;
      return;
    }
    isInspirationLoading.value = true;
    hasReadyInspirationProvider.value = false;
    inspirationResult.value = null;
    inspirationResults.clear();
    inspirationProgresses.clear();
    inspirationErrors.clear();
    inspirationReferences.clear();
    inspirationReferenceSets.clear();
    inspirationIndex.value = 0;
    inspirationProgress.value = 0;
    inspirationError.value = '';
    final stopwatch = Stopwatch()..start();
    try {
      final profiles = await _loadProviderProfiles();
      hasConfiguredInspirationProviders.value = profiles.isNotEmpty;
      final profile = await _resolveInspirationImageProfile();
      if (profile == null) {
        _logger.i(
          () => '[GalleryController] Outfit inspiration skipped reason=noReadyProvider',
        );
        return;
      }
      hasReadyInspirationProvider.value = true;

      await _loadCatalog();
      if (assets.isEmpty) {
        inspirationError.value = lastError.value.isNotEmpty
            ? lastError.value
            : 'gallery_empty'.tr;
        return;
      }

      final referenceSets = <List<CatalogAsset>>[];
      final usedAssetIds = <String>{};
      for (var index = 0; index < 3; index++) {
        final references = _selectInspirationReferences(
          excludedAssetIds: usedAssetIds,
        );
        usedAssetIds.addAll(references.map((asset) => asset.id));
        referenceSets.add(references);
      }
      inspirationReferenceSets.assignAll(referenceSets);
      inspirationResults.assignAll(
        List<GenerationResult?>.filled(referenceSets.length, null),
      );
      inspirationProgresses.assignAll(
        List<double>.filled(referenceSets.length, 0.03),
      );
      inspirationErrors.assignAll(
        List<String>.filled(referenceSets.length, ''),
      );
      inspirationSetVersion.value++;
      showInspiration(0);
      _startInspirationProgress();

      await Future.wait([
        for (var index = 0; index < referenceSets.length; index++)
          _generateInspirationLook(
            index: index,
            profile: profile,
            references: referenceSets[index],
          ),
      ]);

      final completed = inspirationResults.whereType<GenerationResult>();
      if (completed.length != referenceSets.length) {
        inspirationError.value = inspirationErrors.firstWhere(
          (error) => error.isNotEmpty,
          orElse: () => 'inspiration_error_generation'.tr,
        );
      }
      if (completed.isEmpty) {
        inspirationError.value = inspirationErrors.firstWhere(
          (error) => error.isNotEmpty,
          orElse: () => 'inspiration_error_generation'.tr,
        );
      }
      _logger.i(
        () =>
            '[GalleryController] Outfit inspiration completed provider=${profile.providerId} looks=${completed.length}/${referenceSets.length} duration=${stopwatch.elapsedMilliseconds}ms',
      );
    } catch (error) {
      inspirationError.value = 'inspiration_error_generation'.tr;
      _logger.e(
        () =>
            '[GalleryController] Outfit inspiration failed error=${error.runtimeType}',
      );
    } finally {
      _inspirationProgressTimer?.cancel();
      _inspirationProgressTimer = null;
      isInspirationLoading.value = false;
      if (_openInspirationAfterCurrent) {
        _openInspirationAfterCurrent = false;
        unawaited(openInspiration());
      }
    }
  }

  Future<void> _generateInspirationLook({
    required int index,
    required ProviderProfile profile,
    required List<CatalogAsset> references,
  }) async {
    try {
      final maximumReferences = _generationGateway.maximumReferenceImagesFor(
        profile,
      );
      final loadedReferences = await _loadInspirationReferencePhotos(
        references,
        maximumReferences,
      );
      final basePrompt = _buildInspirationPrompt(
        references,
        attachedPhotoRoles: loadedReferences.$2,
      );
      final prompt = await _optimizeInspirationPrompt(
        basePrompt: basePrompt,
        photos: loadedReferences.$1,
        photoRoles: loadedReferences.$2,
      );
      final result = await _generationGateway.generate(
        profile: profile,
        prompt: prompt,
        photos: loadedReferences.$1,
      );
      final processed = await _removeGeneratedBackground(result);
      inspirationResults[index] = processed;
      inspirationProgresses[index] = 1;
      if (inspirationIndex.value == index) {
        inspirationResult.value = processed;
        inspirationProgress.value = 1;
      }
      _logger.i(
        () =>
            '[GalleryController] Inspiration look generated index=$index provider=${profile.providerId}',
      );
    } on ProviderRequestException catch (error) {
      inspirationErrors[index] = _inspirationFailureMessage(error.kind);
      if (inspirationIndex.value == index) {
        inspirationResult.value = null;
      }
      _logger.w(
        () =>
            '[GalleryController] Inspiration look failed index=$index reason=${error.kind.name}',
      );
    } catch (error) {
      inspirationErrors[index] = 'inspiration_error_generation'.tr;
      if (inspirationIndex.value == index) {
        inspirationResult.value = null;
      }
      _logger.e(
        () =>
            '[GalleryController] Inspiration look failed index=$index error=${error.runtimeType}',
      );
    }
  }

  Future<GenerationResult> _removeGeneratedBackground(
    GenerationResult result,
  ) async {
    final service = _backgroundRemovalService;
    if (service == null) return result;
    try {
      final bytes = await service.removeBackground(
        result.bytes,
        mimeType: result.mimeType,
      );
      _logger.i(
        () => '[GalleryController] Inspiration background removed locally',
      );
      return GenerationResult(bytes, mimeType: 'image/png');
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Inspiration background removal fell back error=${error.runtimeType}',
      );
      return result;
    }
  }

  Future<String> _optimizeInspirationPrompt({
    required String basePrompt,
    required List<SelectedPhoto> photos,
    required List<String> photoRoles,
  }) async {
    final optimizer = _promptOptimizationGateway;
    final settings = _providerSettings;
    final textTarget = settings?.defaultTextTarget;
    if (optimizer == null ||
        settings == null ||
        !settings.isPromptOptimizationActive ||
        textTarget == null) {
      return basePrompt;
    }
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
        photoRoles: photoRoles,
      );
      _logger.i(
        () =>
            '[GalleryController] Inspiration prompt optimized textProvider=${textTarget.profile.providerId}',
      );
      return optimized;
    } on ProviderRequestException catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Inspiration prompt optimization fell back reason=${error.kind.name}',
      );
      return basePrompt;
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Inspiration prompt optimization fell back error=${error.runtimeType}',
      );
      return basePrompt;
    }
  }

  void _startInspirationProgress() {
    _inspirationProgressTimer?.cancel();
    _inspirationProgressTimer = Timer.periodic(
      const Duration(milliseconds: 650),
      (_) {
        if (!isInspirationLoading.value) return;
        for (var index = 0; index < inspirationProgresses.length; index++) {
          if (inspirationResults[index] != null ||
              inspirationErrors[index].isNotEmpty) {
            continue;
          }
          final gap = 0.94 - inspirationProgresses[index];
          if (gap <= 0.001) continue;
          inspirationProgresses[index] = min(
            0.94,
            inspirationProgresses[index] + max(0.002, gap * 0.08),
          );
        }
        inspirationProgress.value =
            inspirationIndex.value < inspirationProgresses.length
            ? inspirationProgresses[inspirationIndex.value]
            : 0;
      },
    );
  }

  void showInspiration(int index) {
    if (inspirationResults.isEmpty) return;
    final selected = index.clamp(0, inspirationResults.length - 1).toInt();
    inspirationIndex.value = selected;
    inspirationResult.value = inspirationResults[selected];
    inspirationProgress.value = selected < inspirationProgresses.length
        ? inspirationProgresses[selected]
        : 0;
    inspirationReferences.assignAll(
      selected < inspirationReferenceSets.length
          ? inspirationReferenceSets[selected]
          : const <CatalogAsset>[],
    );
  }

  List<CatalogAsset> _selectInspirationReferences({
    required Set<String> excludedAssetIds,
  }) {
    final eligible = assets
        .where(
          (asset) =>
              !asset.isAdult &&
              asset.imageMayBeSentToProvider &&
              !(asset.gender == CatalogGender.male &&
                  (asset.category == GalleryCategory.outfit ||
                      asset.category == GalleryCategory.animated)),
        )
        .toList();
    final random = Random();
    final selectedIds = <String>{};
    CatalogAsset? choose(Set<GalleryCategory> categories) {
      final candidates = eligible
          .where((asset) => categories.contains(asset.category))
          .toList(growable: false);
      if (candidates.isEmpty) return null;
      final unused = candidates
          .where(
            (asset) =>
                !excludedAssetIds.contains(asset.id) &&
                !selectedIds.contains(asset.id),
          )
          .toList(growable: false);
      final pool = unused.isEmpty ? candidates : unused;
      final selected = pool[random.nextInt(pool.length)];
      selectedIds.add(selected.id);
      return selected;
    }

    return [
      choose({GalleryCategory.outfit, GalleryCategory.animated}),
      choose({GalleryCategory.pose, GalleryCategory.deepPose}),
      choose({GalleryCategory.portrait}),
    ].whereType<CatalogAsset>().toList(growable: false);
  }

  Future<(List<SelectedPhoto>, List<String>)> _loadInspirationReferencePhotos(
    List<CatalogAsset> references,
    int maximum,
  ) async {
    if (maximum <= 0) return (const <SelectedPhoto>[], const <String>[]);
    final photos = <SelectedPhoto>[];
    final roles = <String>[];
    final eligible = references
        .where((asset) => asset.imageMayBeSentToProvider)
        .take(maximum);
    for (final asset in eligible) {
      try {
        final image = await _fetchImageWithThumbnailFallback(
          imageUrl: asset.imageUrl,
          thumbnailUrl: asset.thumbnailUrl,
        );
        photos.add(
          SelectedPhoto(bytes: image.bytes, mimeType: _mimeTypeFor(image.url)),
        );
        roles.add(_inspirationReferenceRole(asset));
      } catch (error) {
        _logger.w(
          () =>
              '[GalleryController] Outfit reference image unavailable error=${error.runtimeType}',
        );
      }
    }
    return (photos, roles);
  }

  String _buildInspirationPrompt(
    List<CatalogAsset> references, {
    List<String> attachedPhotoRoles = const [],
  }) {
    final isEnglish = Get.locale?.languageCode == 'en';
    final portrait = _descriptionFor(references, GalleryCategory.portrait);
    final outfit = _descriptionFor(
      references,
      GalleryCategory.outfit,
      GalleryCategory.animated,
    );
    final pose = _descriptionFor(
      references,
      GalleryCategory.pose,
      GalleryCategory.deepPose,
    );
    final attachedRoleSequence = attachedPhotoRoles.isEmpty
        ? null
        : attachedPhotoRoles.join(' → ');
    if (isEnglish) {
      return [
        'Create one cohesive, photorealistic, full-body fashion editorial image, '
            'not a collage or a grid.',
        if (outfit != null) 'Outfit description: $outfit.',
        if (pose != null) 'Pose description: $pose.',
        if (portrait != null) 'Model identity description: $portrait.',
        if (attachedRoleSequence != null)
          'Attached reference image roles, in order: $attachedRoleSequence.',
        'Reference contract: the person image controls facial identity, face '
            'shape, eyes, nose, mouth, skin tone and hairstyle; preserve that '
            'identity and do not cast a different face. The outfit image '
            'controls silhouette, neckline, sleeves, length, color, material '
            'and pattern; reproduce those garment details without redesigning '
            'them. The pose image controls body orientation, torso angle, '
            'shoulder line, limb placement, hands, feet, head direction and '
            'camera view; match the pose accurately.',
        'Output contract: show one adult person only, from a clear full-body '
            'angle with the complete head, outfit and footwear visible. Keep '
            'realistic anatomy and clothing contact points and consistent '
            'lighting. Use a fully transparent background with a real alpha '
            'channel, not a white or gray backdrop, and add no scenery, floor, '
            'props or colored panel. Do not crop the head or feet, duplicate '
            'the person, blend identities, invent unrequested garments, add '
            'text, or replace the requested pose with a generic standing pose.',
      ].join(' ');
    }
    return [
      '生成一张完整、连贯、写实的全身时尚编辑大片，不要拼贴或多格画面。',
      if (outfit != null) '服装描述：$outfit。',
      if (pose != null) '姿势描述：$pose。',
      if (portrait != null) '人物身份描述：$portrait。',
      if (attachedRoleSequence != null) '参考图用途按顺序为：$attachedRoleSequence。',
      '参考约束：人物图只决定面部身份、脸型、眼睛、鼻子、嘴型、肤色与发型，'
          '必须保持同一人物，不能换成另一张脸；服装图控制廓形、领口、袖型、长度、'
          '颜色、材质和图案，不得重新设计或替换；姿势图控制身体朝向、躯干角度、'
          '肩线、四肢位置、手脚落点、头部朝向和镜头视角，必须准确复现。',
      '输出约束：画面中只出现一位成年人物，以完整全身角度呈现，头部、整套服装和'
          '鞋履均清楚可见。人体结构和衣物贴合处须真实，光线一致。'
          '统一使用真正带 Alpha 通道的完全透明背景，不能使用白色或灰色伪底，'
          '也不要出现地面、室外场景、道具或彩色背板。'
          '不要裁掉头或脚，不要复制人物，不要混合面孔，不要添加未要求的服装、文字，'
          '也不要把指定姿势改成普通站姿。',
    ].join(' ');
  }

  String _inspirationReferenceRole(CatalogAsset asset) =>
      switch (asset.category) {
        GalleryCategory.portrait => 'person identity',
        GalleryCategory.pose || GalleryCategory.deepPose => 'pose',
        _ => 'outfit',
      };

  String? _descriptionFor(
    List<CatalogAsset> references,
    GalleryCategory first, [
    GalleryCategory? second,
  ]) {
    for (final asset in references) {
      if (asset.category == first || asset.category == second) {
        return '${asset.title}: ${asset.prompt}';
      }
    }
    return null;
  }

  String _inspirationFailureMessage(ProviderFailureKind kind) => switch (kind) {
    ProviderFailureKind.network => 'studio_error_network'.tr,
    ProviderFailureKind.authentication => 'studio_error_auth'.tr,
    ProviderFailureKind.quota => 'studio_error_quota'.tr,
    ProviderFailureKind.moderation => 'studio_error_moderation'.tr,
    ProviderFailureKind.request => 'studio_error_request'.tr,
    ProviderFailureKind.unsupportedInput => 'studio_error_unsupported'.tr,
  };

  void useInspirationInStudio() {
    final current = inspirationResult.value;
    if (current == null) return;
    Get.find<StudioController>().attachCatalogPhoto(
      PhotoRole.outfit,
      SelectedPhoto(bytes: current.bytes, mimeType: current.mimeType),
    );
    Get.toNamed<void>(AppRoutes.studio);
  }

  void updateSearch(String value) {
    searchText.value = value;
    visibleLimit.value = pageSize;
    if (searchController.text != value) {
      searchController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  void updateStudioCatalogSearch(String value) {
    studioCatalogSearchText.value = value;
  }

  bool matchesStudioCatalogSearch(CatalogAsset asset) {
    final query = studioCatalogSearchText.value.trim().toLowerCase();
    if (query.isEmpty) return true;
    return <String>[
      asset.title,
      asset.titleZh,
      asset.titleEn,
      asset.prompt,
      asset.promptZh,
      asset.promptEn,
      ...asset.tags,
    ].any((value) => value.toLowerCase().contains(query));
  }

  void clearStudioCatalogSearch() {
    studioCatalogSearchController.clear();
    studioCatalogSearchText.value = '';
  }

  void clearSearch() {
    searchController.clear();
    searchText.value = '';
    visibleLimit.value = pageSize;
  }

  void beginSearch() {
    clearSearch();
    Get.toNamed<void>(AppRoutes.gallerySearch);
  }

  void selectCategory(GalleryCategory category) {
    selectedCategory.value = category;
    visibleLimit.value = pageSize;
  }

  Future<bool> refreshCatalog() async {
    await _loadCatalog(force: true);
    if (lastError.value.isNotEmpty) return false;
    for (final key in libraryVisibleLimits.keys.toList()) {
      libraryVisibleLimits[key] = pageSize;
    }
    visibleLimit.value = pageSize;
    return true;
  }

  void selectLibraryCategory(GalleryCategory category) {
    selectedCategory.value = category;
  }

  String libraryKeyFor(GalleryCategory category) => switch (category) {
    GalleryCategory.outfit || GalleryCategory.animated => 'outfit',
    GalleryCategory.portrait => 'portrait',
    _ => 'pose',
  };

  bool hasActiveLibraryFilter(GalleryCategory category) =>
      activeFilterCountFor(category) > 0;

  int activeFilterCountFor(GalleryCategory category) => switch (category) {
    GalleryCategory.outfit || GalleryCategory.animated =>
      (showAdultContent.value ? 1 : 0) +
          (selectedOutfitGender.value == null ? 0 : 1) +
          selectedOutfitCategories.length,
    GalleryCategory.portrait =>
      (showAdultContent.value ? 1 : 0) +
          (selectedPortraitSection.value == null ? 0 : 1) +
          (selectedPortraitHairLength.value == null ? 0 : 1) +
          (selectedPortraitHairStyle.value == null ? 0 : 1) +
          (showPopularPortraitsOnly.value ? 1 : 0),
    _ =>
      (showAdultContent.value ? 1 : 0) +
          (selectedPoseRender.value == PoseRenderFilter.model ? 0 : 1) +
          (selectedPoseLine.value == null ? 0 : 1) +
          (selectedPoseCategory.value == null ? 0 : 1) +
          (selectedPoseAngle.value == null ? 0 : 1),
  };

  void applyPoseFilter({
    required PoseRenderFilter render,
    required String? line,
    required String? category,
    required String? angle,
  }) {
    selectedPoseRender.value = render;
    selectedPoseLine.value = line;
    selectedPoseCategory.value = category;
    selectedPoseAngle.value = angle;
    libraryVisibleLimits['pose'] = pageSize;
    for (final asset in assets) {
      if (asset.category == GalleryCategory.pose) {
        selectedAngleIndices.remove(asset.id);
      }
    }
    final requestedAngle = angle;
    if (requestedAngle == null) return;
    for (final asset in assets) {
      if (asset.category != GalleryCategory.pose) continue;
      final angles = anglesFor(asset);
      final index = angles.indexWhere(
        (candidate) =>
            _canonicalPoseAngle(candidate.titleZh) ==
            _canonicalPoseAngle(requestedAngle),
      );
      if (index >= 0) selectedAngleIndices[asset.id] = index;
    }
  }

  void resetPoseFilter() {
    applyPoseFilter(
      render: PoseRenderFilter.model,
      line: null,
      category: null,
      angle: null,
    );
  }

  void applyOutfitFilter({
    required CatalogGender? gender,
    required Set<OutfitCategoryFilter> categories,
  }) {
    selectedOutfitGender.value = gender;
    selectedOutfitCategories.assignAll(categories);
    libraryVisibleLimits['outfit'] = pageSize;
  }

  void resetOutfitFilter() {
    applyOutfitFilter(gender: null, categories: const {});
  }

  void applyPortraitFilter({
    required String? section,
    required String? hairLength,
    required String? hairStyle,
    required bool popularOnly,
  }) {
    selectedPortraitSection.value = section;
    selectedPortraitHairLength.value = hairLength;
    selectedPortraitHairStyle.value = hairStyle;
    showPopularPortraitsOnly.value = popularOnly;
    libraryVisibleLimits['portrait'] = pageSize;
  }

  void resetPortraitFilter() {
    applyPortraitFilter(
      section: null,
      hairLength: null,
      hairStyle: null,
      popularOnly: false,
    );
  }

  void selectAngle(String assetId, int index) {
    selectedAngleIndices[assetId] = index;
  }

  CatalogPoseRenderMode _activePoseRenderMode() =>
      selectedPoseRender.value == PoseRenderFilter.depth
      ? CatalogPoseRenderMode.depth
      : CatalogPoseRenderMode.model;

  List<CatalogAngle> anglesFor(CatalogAsset asset) {
    if (asset.category != GalleryCategory.pose) return asset.angles;
    final media = asset.poseMediaByRender[_activePoseRenderMode()];
    return media?.angles ?? asset.angles;
  }

  int selectedAngleIndexFor(CatalogAsset asset) {
    final angles = anglesFor(asset);
    if (angles.isEmpty) return 0;
    return (selectedAngleIndices[asset.id] ?? 0)
        .clamp(0, angles.length - 1)
        .toInt();
  }

  String imageUrlFor(CatalogAsset asset) {
    if (asset.category == GalleryCategory.pose) {
      final media = asset.poseMediaByRender[_activePoseRenderMode()];
      if (media == null) return asset.imageUrl;
      if (media.angles.isEmpty) return media.imageUrl;
      return media.angles[selectedAngleIndexFor(asset)].imageUrl;
    }
    if (asset.angles.isEmpty) return asset.imageUrl;
    final index = selectedAngleIndexFor(asset);
    return asset.angles[index].imageUrl;
  }

  String thumbnailUrlFor(CatalogAsset asset) {
    if (asset.category == GalleryCategory.pose) {
      final media = asset.poseMediaByRender[_activePoseRenderMode()];
      if (media == null) return asset.thumbnailUrl;
      if (media.angles.isEmpty) return media.thumbnailUrl;
      return media.angles[selectedAngleIndexFor(asset)].thumbnailUrl;
    }
    if (asset.angles.isEmpty) return asset.thumbnailUrl;
    final index = selectedAngleIndexFor(asset);
    return asset.angles[index].thumbnailUrl;
  }

  Future<Uint8List> loadImage(String url) =>
      _imageRequests.putIfAbsent(url, () => _loadImage(url));

  Future<Uint8List> _loadImage(String url) async {
    try {
      return await _catalogRepository.fetchImage(url);
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Catalog image load failed error=${error.runtimeType}',
      );
      rethrow;
    } finally {
      _imageRequests.removeWhere((key, _) => key == url);
    }
  }

  Future<({Uint8List bytes, String url})> _fetchImageWithThumbnailFallback({
    required String imageUrl,
    required String thumbnailUrl,
  }) async {
    try {
      return (
        bytes: await _catalogRepository.fetchImage(imageUrl),
        url: imageUrl,
      );
    } catch (error) {
      if (thumbnailUrl == imageUrl) rethrow;
      _logger.w(
        () =>
            '[GalleryController] Catalog image uses thumbnail fallback error=${error.runtimeType}',
      );
      return (
        bytes: await _catalogRepository.fetchImage(thumbnailUrl),
        url: thumbnailUrl,
      );
    }
  }

  void setAdultContentVisible(bool value) {
    showAdultContent.value = value;
    visibleLimit.value = pageSize;
    for (final key in libraryVisibleLimits.keys.toList()) {
      libraryVisibleLimits[key] = pageSize;
    }
  }

  List<LibraryFilterOption> poseRenderOptions({
    required bool includeAdult,
    required PoseRenderFilter render,
    String? line,
    String? category,
    String? angle,
  }) => [
    for (final option in const [
      (PoseRenderFilter.model, '白模图', 'Mannequin', CatalogPoseRenderMode.model),
      (PoseRenderFilter.depth, '深度图', 'Depth map', CatalogPoseRenderMode.depth),
    ])
      LibraryFilterOption(
        value: option.$1.name,
        labelZh: option.$2,
        labelEn: option.$3,
        count: _posePhotoCount(
          includeAdult: includeAdult,
          render: render,
          mode: option.$4,
          line: line,
          category: category,
          angle: angle,
        ),
      ),
  ];

  List<LibraryFilterOption> poseLineOptions({
    required bool includeAdult,
    required PoseRenderFilter render,
    String? category,
    String? angle,
  }) {
    final options = <LibraryFilterOption>[
      LibraryFilterOption(
        value: null,
        labelZh: '全部',
        labelEn: 'All',
        count: _posePhotoCount(
          includeAdult: includeAdult,
          render: render,
          category: category,
          angle: angle,
        ),
      ),
    ];
    for (final line in const ['全身·标准', '上半身', '全身·性感', '双人互动']) {
      options.add(
        LibraryFilterOption(
          value: line,
          labelZh: _poseLineLabel(line, english: false),
          labelEn: _poseLineLabel(line, english: true),
          count: _posePhotoCount(
            includeAdult: includeAdult,
            render: render,
            line: line,
            category: category,
            angle: angle,
          ),
          isAdult: _isAdultPoseLine(line),
        ),
      );
    }
    return options;
  }

  List<LibraryFilterOption> poseCategoryOptions({
    required bool includeAdult,
    required PoseRenderFilter render,
    String? line,
    String? angle,
  }) {
    final values =
        assets
            .where(
              (asset) =>
                  asset.category == GalleryCategory.pose &&
                  _matchesPoseDraft(
                    asset,
                    includeAdult: includeAdult,
                    render: render,
                    line: line,
                  ) &&
                  asset.poseCategory != null,
            )
            .map((asset) => asset.poseCategory!)
            .toSet()
            .toList(growable: false)
          ..sort();
    return [
      LibraryFilterOption(
        value: null,
        labelZh: '全部分类',
        labelEn: 'All categories',
        count: _posePhotoCount(
          includeAdult: includeAdult,
          render: render,
          line: line,
          angle: angle,
        ),
      ),
      for (final value in values)
        LibraryFilterOption(
          value: value,
          labelZh: _poseCategoryLabel(value, english: false),
          labelEn: _poseCategoryLabel(value, english: true),
          count: _posePhotoCount(
            includeAdult: includeAdult,
            render: render,
            line: line,
            category: value,
            angle: angle,
          ),
        ),
    ];
  }

  List<LibraryFilterOption> poseAngleOptions({
    required bool includeAdult,
    required PoseRenderFilter render,
    String? line,
    String? category,
  }) {
    const angles = ['正面', '俯视', '仰视', '侧面', '斜侧'];
    return [
      LibraryFilterOption(
        value: null,
        labelZh: '全部视角',
        labelEn: 'All angles',
        count: _posePhotoCount(
          includeAdult: includeAdult,
          render: render,
          line: line,
          category: category,
        ),
      ),
      for (final angle in angles)
        LibraryFilterOption(
          value: angle,
          labelZh: angle,
          labelEn: _poseAngleLabel(angle, english: true),
          count: _posePhotoCount(
            includeAdult: includeAdult,
            render: render,
            line: line,
            category: category,
            angle: angle,
          ),
        ),
    ];
  }

  List<LibraryFilterOption> portraitSectionOptions({
    required bool includeAdult,
    String? hairLength,
    String? hairStyle,
    bool popularOnly = false,
  }) {
    final values = const [
      ('正脸', '正脸参考', 'Front reference'),
      ('生活照', '造型氛围', 'Styled ambience'),
    ];
    return [
      LibraryFilterOption(
        value: null,
        labelZh: '全部人像',
        labelEn: 'All portraits',
        count: _portraitCount(
          includeAdult: includeAdult,
          hairLength: hairLength,
          hairStyle: hairStyle,
          popularOnly: popularOnly,
        ),
      ),
      for (final value in values)
        LibraryFilterOption(
          value: value.$1,
          labelZh: value.$2,
          labelEn: value.$3,
          count: _portraitCount(
            includeAdult: includeAdult,
            section: value.$1,
            hairLength: hairLength,
            hairStyle: hairStyle,
            popularOnly: popularOnly,
          ),
        ),
    ];
  }

  List<LibraryFilterOption> portraitHairLengthOptions({
    required bool includeAdult,
    String? section,
    String? hairStyle,
    bool popularOnly = false,
  }) {
    final values = const [
      ('短发', '短发', 'Short'),
      ('中长发', '中发', 'Medium'),
      ('半长发', '中长发', 'Medium long'),
      ('长发', '长发', 'Long'),
    ];
    return [
      LibraryFilterOption(
        value: null,
        labelZh: '全部发长',
        labelEn: 'All lengths',
        count: _portraitCount(
          includeAdult: includeAdult,
          section: section,
          hairStyle: hairStyle,
          popularOnly: popularOnly,
        ),
      ),
      for (final value in values)
        LibraryFilterOption(
          value: value.$1,
          labelZh: value.$2,
          labelEn: value.$3,
          count: _portraitCount(
            includeAdult: includeAdult,
            section: section,
            hairLength: value.$1,
            hairStyle: hairStyle,
            popularOnly: popularOnly,
          ),
        ),
    ];
  }

  List<LibraryFilterOption> portraitHairStyleOptions({
    required bool includeAdult,
    String? section,
    String? hairLength,
    bool popularOnly = false,
  }) {
    final values =
        assets
            .where(
              (asset) =>
                  asset.category == GalleryCategory.portrait &&
                  _matchesPortraitDraft(
                    asset,
                    includeAdult: includeAdult,
                    section: section,
                    hairLength: hairLength,
                    popularOnly: popularOnly,
                  ) &&
                  asset.portraitHairStyle != null,
            )
            .map((asset) => asset.portraitHairStyle!)
            .toSet()
            .toList(growable: false)
          ..sort();
    return [
      LibraryFilterOption(
        value: null,
        labelZh: '全部发型',
        labelEn: 'All hairstyles',
        count: _portraitCount(
          includeAdult: includeAdult,
          section: section,
          hairLength: hairLength,
          popularOnly: popularOnly,
        ),
      ),
      for (final value in values)
        LibraryFilterOption(
          value: value,
          labelZh: value,
          labelEn: value,
          count: _portraitCount(
            includeAdult: includeAdult,
            section: section,
            hairLength: hairLength,
            hairStyle: value,
            popularOnly: popularOnly,
          ),
        ),
    ];
  }

  int portraitPopularCount({
    required bool includeAdult,
    required bool popularOnly,
    String? section,
    String? hairLength,
    String? hairStyle,
  }) => _portraitCount(
    includeAdult: includeAdult,
    section: section,
    hairLength: hairLength,
    hairStyle: hairStyle,
    popularOnly: popularOnly,
  );

  List<LibraryFilterOption> outfitGenderOptions({
    required bool includeAdult,
    required Set<OutfitCategoryFilter> categories,
  }) => [
    LibraryFilterOption(
      value: null,
      labelZh: '全部',
      labelEn: 'All',
      count: _outfitCount(includeAdult: includeAdult, categories: categories),
    ),
    LibraryFilterOption(
      value: CatalogGender.female.name,
      labelZh: '女装',
      labelEn: 'Womenswear',
      count: _outfitCount(
        includeAdult: includeAdult,
        gender: CatalogGender.female,
        categories: categories,
      ),
    ),
    LibraryFilterOption(
      value: CatalogGender.male.name,
      labelZh: '男装',
      labelEn: 'Menswear',
      count: _outfitCount(
        includeAdult: includeAdult,
        gender: CatalogGender.male,
        categories: categories,
      ),
    ),
  ];

  List<LibraryFilterOption> outfitCategoryOptions({
    required bool includeAdult,
    CatalogGender? gender,
  }) => [
    LibraryFilterOption(
      value: null,
      labelZh: '全部分类',
      labelEn: 'All categories',
      count: _outfitCount(includeAdult: includeAdult, gender: gender),
    ),
    for (final category in OutfitCategoryFilter.values)
      LibraryFilterOption(
        value: category.name,
        labelZh: _outfitCategoryLabel(category, english: false),
        labelEn: _outfitCategoryLabel(category, english: true),
        count: _outfitCount(
          includeAdult: includeAdult,
          gender: gender,
          categories: {category},
        ),
      ),
  ];

  int filteredResourceCountFor(GalleryCategory category) =>
      filteredAssetsFor(category).fold<int>(
        0,
        (total, asset) =>
            total +
            (category == GalleryCategory.pose &&
                    asset.category == GalleryCategory.pose
                ? anglesFor(asset).length
                : 1),
      );

  int _posePhotoCount({
    required bool includeAdult,
    required PoseRenderFilter render,
    CatalogPoseRenderMode? mode,
    String? line,
    String? category,
    String? angle,
  }) {
    final renderMode =
        mode ??
        (render == PoseRenderFilter.depth
            ? CatalogPoseRenderMode.depth
            : CatalogPoseRenderMode.model);
    return assets
        .where((asset) {
          if (!_matchesPoseDraft(
            asset,
            includeAdult: includeAdult,
            render: render,
            line: line,
            category: category,
            angle: angle,
          )) {
            return false;
          }
          final media = asset.poseMediaByRender[renderMode];
          return media != null && media.angles.isNotEmpty;
        })
        .fold<int>(0, (total, asset) {
          final media = asset.poseMediaByRender[renderMode]!;
          if (angle == null) return total + media.angles.length;
          return total +
              media.angles
                  .where(
                    (item) =>
                        _canonicalPoseAngle(item.titleZh) ==
                        _canonicalPoseAngle(angle),
                  )
                  .length;
        });
  }

  int _portraitCount({
    required bool includeAdult,
    String? section,
    String? hairLength,
    String? hairStyle,
    bool popularOnly = false,
  }) => assets
      .where(
        (asset) => _matchesPortraitDraft(
          asset,
          includeAdult: includeAdult,
          section: section,
          hairLength: hairLength,
          hairStyle: hairStyle,
          popularOnly: popularOnly,
        ),
      )
      .length;

  int _outfitCount({
    required bool includeAdult,
    CatalogGender? gender,
    Set<OutfitCategoryFilter> categories = const {},
  }) => assets.where((asset) {
    if (asset.category != GalleryCategory.outfit &&
        asset.category != GalleryCategory.animated) {
      return false;
    }
    if (!includeAdult && asset.isAdult) return false;
    if (gender != null && asset.gender != gender) return false;
    if (categories.isEmpty) return true;
    return categories.any(
      (category) => _matchesOutfitCategory(asset.tags, category),
    );
  }).length;

  bool _matchesPoseDraft(
    CatalogAsset asset, {
    required bool includeAdult,
    required PoseRenderFilter render,
    String? line,
    String? category,
    String? angle,
  }) {
    if (asset.category != GalleryCategory.pose) return false;
    if (!includeAdult && asset.isAdult) return false;
    final renderMode = render == PoseRenderFilter.depth
        ? CatalogPoseRenderMode.depth
        : CatalogPoseRenderMode.model;
    final media = asset.poseMediaByRender[renderMode];
    if (media == null || media.angles.isEmpty) return false;
    if (line != null && asset.poseLine != line) return false;
    if (category != null && asset.poseCategory != category) return false;
    if (angle != null &&
        !media.angles.any(
          (item) =>
              _canonicalPoseAngle(item.titleZh) == _canonicalPoseAngle(angle),
        )) {
      return false;
    }
    return true;
  }

  bool _matchesPortraitDraft(
    CatalogAsset asset, {
    required bool includeAdult,
    String? section,
    String? hairLength,
    String? hairStyle,
    bool popularOnly = false,
  }) {
    if (asset.category != GalleryCategory.portrait) return false;
    if (!includeAdult && asset.isAdult) return false;
    if (section != null && asset.portraitSection != section) return false;
    if (hairLength != null && asset.portraitHairLength != hairLength) {
      return false;
    }
    if (hairStyle != null && asset.portraitHairStyle != hairStyle) {
      return false;
    }
    if (popularOnly && !asset.isPopular) return false;
    return true;
  }

  bool _isAdultPoseLine(String? line) => const {'全身·性感', '双人互动'}.contains(line);

  String _canonicalPoseAngle(String value) => switch (value) {
    '俯拍' || '俯视' => '俯视',
    '仰拍' || '仰视' => '仰视',
    _ => value,
  };

  String _poseLineLabel(String value, {required bool english}) =>
      switch (value) {
        '全身·标准' => english ? 'Full body · Standard' : '全身单人・标准系',
        '上半身' => english ? 'Upper body · Solo' : '上半身单人',
        '全身·性感' => english ? 'Full body · Sensual' : '全身单人・性感系',
        '双人互动' => english ? 'Duo interaction' : '双人缠绵',
        _ => value,
      };

  String _poseCategoryLabel(String value, {required bool english}) {
    if (!english) return value;
    return switch (value) {
      '侧位' => 'Side position',
      '侧坐·鸭子坐' => 'Side seated',
      '前倾' => 'Leaning forward',
      '可爱' => 'Cute',
      '后仰' => 'Leaning back',
      '后入位' => 'Rear position',
      '坐位' => 'Seated',
      '坐姿' => 'Sitting',
      '对面坐位' => 'Facing seated',
      '性感·大胆' => 'Bold',
      '扭身' => 'Twist',
      '挤胸·乳沟' => 'Chest emphasis',
      '正面位' => 'Front position',
      '特殊' => 'Special',
      '立位' => 'Standing position',
      '立位贴身' => 'Standing close',
      '站姿' => 'Standing',
      '背面坐位' => 'Rear seated',
      '贴脸' => 'Face to face',
      '跪立' => 'Kneeling',
      '跪立·趴姿' => 'Kneeling and prone',
      '蹲姿' => 'Squatting',
      '躺卧' => 'Lying',
      '骑乘位' => 'Riding position',
      _ => value,
    };
  }

  String _poseAngleLabel(String value, {required bool english}) {
    if (!english) return value;
    return switch (value) {
      '正面' => 'Front',
      '俯视' => 'High angle',
      '仰视' => 'Low angle',
      '侧面' => 'Side',
      '斜侧' => 'Three quarter',
      _ => value,
    };
  }

  String _outfitCategoryLabel(
    OutfitCategoryFilter category, {
    required bool english,
  }) => switch (category) {
    OutfitCategoryFilter.spring => english ? 'Spring' : '春季',
    OutfitCategoryFilter.summer => english ? 'Summer' : '夏季',
    OutfitCategoryFilter.autumn => english ? 'Autumn' : '秋季',
    OutfitCategoryFilter.winter => english ? 'Winter' : '冬季',
    OutfitCategoryFilter.underwear => english ? 'Underwear' : '内衣',
    OutfitCategoryFilter.party => english ? 'Party' : '派对',
    OutfitCategoryFilter.swimwear => english ? 'Swimwear' : '泳装',
    OutfitCategoryFilter.sexy => english ? 'Sensual' : '性感',
  };

  List<CatalogAsset> filteredAssetsFor(GalleryCategory category) {
    return assets
        .where(
          (asset) =>
              _matchesLibraryCategory(asset, category) &&
              (showAdultContent.value || !asset.isAdult) &&
              _matchesLibraryFacet(asset, category: category),
        )
        .toList(growable: false);
  }

  List<CatalogAsset> visibleAssetsFor(GalleryCategory category) {
    final key = libraryKeyFor(category);
    final limit = libraryVisibleLimits[key] ?? pageSize;
    return filteredAssetsFor(category).take(limit).toList(growable: false);
  }

  bool hasMoreFor(GalleryCategory category) {
    final key = libraryKeyFor(category);
    final limit = libraryVisibleLimits[key] ?? pageSize;
    return filteredAssetsFor(category).length > limit;
  }

  bool loadMoreFor(GalleryCategory category) {
    final key = libraryKeyFor(category);
    final limit = libraryVisibleLimits[key] ?? pageSize;
    if (filteredAssetsFor(category).length <= limit) return false;
    libraryVisibleLimits[key] = limit + pageSize;
    return hasMoreFor(category);
  }

  List<CatalogAsset> get filteredAssets {
    return assets
        .where((asset) {
          final maturityMatches = showAdultContent.value || !asset.isAdult;
          return _matchesLibraryCategory(asset, selectedCategory.value) &&
              maturityMatches &&
              _matchesLibraryFacet(asset, category: selectedCategory.value);
        })
        .toList(growable: false);
  }

  bool _matchesLibraryCategory(CatalogAsset asset, GalleryCategory category) =>
      switch (category) {
        GalleryCategory.all => true,
        GalleryCategory.pose =>
          asset.category == GalleryCategory.pose ||
              asset.category == GalleryCategory.deepPose,
        GalleryCategory.outfit =>
          asset.category == GalleryCategory.outfit ||
              asset.category == GalleryCategory.animated,
        _ => asset.category == category,
      };

  List<CatalogAsset> get searchResults {
    final query = searchText.value.trim().toLowerCase();
    return assets
        .where((asset) {
          if (!showAdultContent.value && asset.isAdult) return false;
          if (query.isEmpty) return true;
          final haystack = [
            asset.titleZh,
            asset.titleEn,
            asset.categoryLabelZh,
            asset.categoryLabelEn,
            asset.promptZh,
            asset.promptEn,
            ...asset.tags,
          ].join(' ').toLowerCase();
          return haystack.contains(query);
        })
        .toList(growable: false);
  }

  List<CatalogAsset> get visibleAssets =>
      filteredAssets.take(visibleLimit.value).toList(growable: false);

  bool get hasMore => filteredAssets.length > visibleLimit.value;

  List<CatalogAsset> get visibleSearchResults =>
      searchResults.take(visibleLimit.value).toList(growable: false);

  bool get hasMoreSearchResults => searchResults.length > visibleLimit.value;

  bool _matchesLibraryFacet(
    CatalogAsset asset, {
    required GalleryCategory category,
  }) {
    if (category == GalleryCategory.portrait) {
      return _matchesPortraitDraft(
        asset,
        includeAdult: showAdultContent.value,
        section: selectedPortraitSection.value,
        hairLength: selectedPortraitHairLength.value,
        hairStyle: selectedPortraitHairStyle.value,
        popularOnly: showPopularPortraitsOnly.value,
      );
    }

    if (category == GalleryCategory.outfit ||
        category == GalleryCategory.animated) {
      final gender = selectedOutfitGender.value;
      if (gender != null && asset.gender != gender) return false;
      if (selectedOutfitCategories.isEmpty) return true;
      return selectedOutfitCategories.any(
        (filter) => _matchesOutfitCategory(asset.tags, filter),
      );
    }

    return _matchesPoseDraft(
      asset,
      includeAdult: showAdultContent.value,
      render: selectedPoseRender.value,
      line: selectedPoseLine.value,
      category: selectedPoseCategory.value,
      angle: selectedPoseAngle.value,
    );
  }

  bool _matchesOutfitCategory(
    List<String> tags,
    OutfitCategoryFilter category,
  ) {
    final terms = switch (category) {
      OutfitCategoryFilter.spring => const {'春', '春季', 'Spring'},
      OutfitCategoryFilter.summer => const {'夏', '夏季', 'Summer'},
      OutfitCategoryFilter.autumn => const {'秋', '秋季', 'Autumn'},
      OutfitCategoryFilter.winter => const {'冬', '冬季', 'Winter'},
      OutfitCategoryFilter.underwear => const {'内衣', 'Underwear'},
      OutfitCategoryFilter.party => const {'派对', '派对礼服', 'Party'},
      OutfitCategoryFilter.swimwear => const {'泳装', 'Swimsuit', 'Swimwear'},
      OutfitCategoryFilter.sexy => const {'性感', 'Sexy'},
    };
    return tags.any(terms.contains);
  }

  void loadMore() => visibleLimit.value += pageSize;

  CatalogAsset? assetById(String id) {
    for (final asset in assets) {
      if (asset.id == id) return asset;
    }
    return null;
  }

  Future<String?> useAssetInStudio(
    CatalogAsset asset, {
    String? imageUrl,
  }) async {
    try {
      final studioController = Get.find<StudioController>();
      if (!asset.imageMayBeSentToProvider) {
        studioController.addCatalogOutfitDescription(asset.prompt);
        _logger.i(
          () => '[GalleryController] Catalog outfit description added to studio imageSent=false',
        );
        return null;
      }
      final image = await _fetchImageWithThumbnailFallback(
        imageUrl: imageUrl ?? imageUrlFor(asset),
        thumbnailUrl: thumbnailUrlFor(asset),
      );
      final selected = SelectedPhoto(
        bytes: image.bytes,
        mimeType: _mimeTypeFor(image.url),
      );
      final role = switch (asset.category) {
        GalleryCategory.pose || GalleryCategory.deepPose => PhotoRole.pose,
        GalleryCategory.outfit || GalleryCategory.animated => PhotoRole.outfit,
        GalleryCategory.portrait => PhotoRole.person,
        GalleryCategory.all => PhotoRole.person,
      };
      studioController.attachCatalogPhoto(role, selected);
      _logger.i(
        () =>
            '[GalleryController] Catalog asset prepared for studio category=${asset.category.name}',
      );
      return null;
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Catalog asset could not be prepared error=${error.runtimeType}',
      );
      return 'gallery_asset_load_error'.tr;
    }
  }

  String _mimeTypeFor(String url) {
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? url.toLowerCase();
    if (path.endsWith('.webp')) return 'image/webp';
    if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return 'image/jpeg';
    if (path.endsWith('.png')) return 'image/png';
    return 'image/jpeg';
  }

  @override
  void onClose() {
    _inspirationProgressTimer?.cancel();
    searchController.dispose();
    studioCatalogSearchController.dispose();
    super.onClose();
  }
}
