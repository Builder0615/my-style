import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../settings/domain/provider_profile.dart';
import '../../settings/domain/provider_repository.dart';
import '../../studio/controllers/studio_controller.dart';
import '../../studio/domain/generation_gateway.dart';
import '../../studio/domain/generation_types.dart';
import '../domain/catalog_asset.dart';
import '../domain/catalog_repository.dart';
import '../domain/inspiration_repository.dart';
import '../domain/library_filter.dart';

class GalleryController extends GetxController {
  factory GalleryController({
    required CatalogRepository catalogRepository,
    required CatalogStateRepository stateRepository,
    required InspirationRepository inspirationRepository,
    required ProviderRepository providerRepository,
    required GenerationGateway generationGateway,
    required Logger logger,
  }) => GalleryController._(
    catalogRepository,
    stateRepository,
    inspirationRepository,
    providerRepository,
    generationGateway,
    logger,
  );

  GalleryController._(
    this._catalogRepository,
    this._stateRepository,
    this._inspirationRepository,
    this._providerRepository,
    this._generationGateway,
    this._logger,
  );

  static const pageSize = 60;

  final CatalogRepository _catalogRepository;
  final CatalogStateRepository _stateRepository;
  final InspirationRepository _inspirationRepository;
  final ProviderRepository _providerRepository;
  final GenerationGateway _generationGateway;
  final Logger _logger;
  final _imageRequests = <String, Future<Uint8List>>{};
  Future<void>? _catalogLoad;
  bool _openInspirationAfterCurrent = false;

  final assets = <CatalogAsset>[].obs;
  final favorites = <String>{}.obs;
  final promptMixIds = <String>{}.obs;
  final recentIds = <String>[].obs;
  final selectedCategory = GalleryCategory.pose.obs;
  final selectedPoseSource = PoseSourceFilter.standard.obs;
  final selectedPoseCategories = <PoseCategoryFilter>{}.obs;
  final selectedOutfitGender = Rxn<CatalogGender>();
  final selectedOutfitCategories = <OutfitCategoryFilter>{}.obs;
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
  final inspirationResults = <GenerationResult>[].obs;
  final inspirationReferences = <CatalogAsset>[].obs;
  final inspirationReferenceSets = <List<CatalogAsset>>[].obs;
  final inspirationIndex = 0.obs;
  final inspirationSetVersion = 0.obs;
  final inspirationError = ''.obs;
  final searchController = TextEditingController();
  final studioCatalogSearchController = TextEditingController();
  Timer? _inspirationProgressTimer;
  double _inspirationProgressCeiling = 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadInitial());
  }

  Future<void> loadInitial() async {
    await Future.wait([_loadCatalog(), _loadLocalState()]);
    if (!await _restoreTodayInspiration()) unawaited(openInspiration());
  }

  Future<bool> _restoreTodayInspiration() async {
    try {
      final snapshot = await _inspirationRepository.loadForDay(DateTime.now());
      if (snapshot == null) return false;

      final results = <GenerationResult>[];
      for (final look in snapshot.looks) {
        results.add(
          GenerationResult(
            await _inspirationRepository.readLook(look),
            mimeType: look.mimeType,
          ),
        );
      }
      if (results.length != 3) return false;

      final assetsById = {for (final asset in assets) asset.id: asset};
      final referenceSets = snapshot.looks
          .map(
            (look) => look.referenceAssetIds
                .map((id) => assetsById[id])
                .whereType<CatalogAsset>()
                .toList(growable: false),
          )
          .toList(growable: false);
      inspirationResults.assignAll(results);
      inspirationReferenceSets.assignAll(referenceSets);
      inspirationSetVersion.value++;
      showInspiration(0);
      inspirationError.value = '';
      _logger.i(() => '[GalleryController] Daily inspiration restored looks=3');
      return true;
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Daily inspiration restore failed error=${error.runtimeType}',
      );
      return false;
    }
  }

  Future<void> ensureCatalogLoaded() async {
    await Future.wait([_loadCatalog(), _loadLocalState()]);
  }

  Future<void> handleProviderConfigurationChanged() async {
    final profiles = await _providerRepository.loadProfiles();
    final configured = profiles.isNotEmpty;
    final ready = profiles.any((profile) => profile.isReady);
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
    _startInspirationProgress();
    hasReadyInspirationProvider.value = false;
    inspirationResult.value = null;
    inspirationResults.clear();
    inspirationReferences.clear();
    inspirationReferenceSets.clear();
    inspirationIndex.value = 0;
    inspirationError.value = '';
    final stopwatch = Stopwatch()..start();
    try {
      final profiles = await _providerRepository.loadProfiles();
      hasConfiguredInspirationProviders.value = profiles.isNotEmpty;
      ProviderProfile? profile;
      for (final candidate in profiles) {
        if (candidate.isReady) {
          profile = candidate;
          break;
        }
      }
      if (profile == null) {
        _logger.i(
          () => '[GalleryController] Outfit inspiration skipped reason=noReadyProvider',
        );
        return;
      }
      hasReadyInspirationProvider.value = true;

      await _loadCatalog();
      _raiseInspirationProgress(value: 0.1, ceiling: 0.31);
      if (assets.isEmpty) {
        inspirationError.value = lastError.value.isNotEmpty
            ? lastError.value
            : 'gallery_empty'.tr;
        return;
      }

      final generated = <GenerationResult>[];
      final referenceSets = <List<CatalogAsset>>[];
      final usedAssetIds = <String>{};
      final storedLooks = <InspirationLookContent>[];
      for (var index = 0; index < 3; index++) {
        _raiseInspirationProgress(
          value: 0.1 + (index * 0.27),
          ceiling: 0.31 + (index * 0.31),
        );
        final references = _selectInspirationReferences(
          excludedAssetIds: usedAssetIds,
        );
        inspirationReferences.assignAll(references);
        usedAssetIds.addAll(references.map((asset) => asset.id));
        final photos = await _loadInspirationReferencePhotos(
          references,
          _generationGateway.maximumReferenceImagesFor(profile),
        );
        final result = await _generationGateway.generate(
          profile: profile,
          prompt: _buildInspirationPrompt(references),
          photos: photos,
        );
        generated.add(result);
        referenceSets.add(references);
        storedLooks.add((
          bytes: result.bytes,
          mimeType: result.mimeType,
          referenceAssetIds: references.map((asset) => asset.id).toList(),
        ));
        _raiseInspirationProgress(
          value: 0.37 + (index * 0.285),
          ceiling: 0.62 + (index * 0.165),
        );
      }

      try {
        await _inspirationRepository.saveForDay(DateTime.now(), storedLooks);
      } catch (error) {
        _logger.w(
          () =>
              '[GalleryController] Daily inspiration cache save failed error=${error.runtimeType}',
        );
      }
      inspirationResults.assignAll(generated);
      inspirationReferenceSets.assignAll(referenceSets);
      inspirationSetVersion.value++;
      showInspiration(0);
      inspirationProgress.value = 1;
      _logger.i(
        () =>
            '[GalleryController] Outfit inspiration generated provider=${profile!.providerId} looks=${generated.length} duration=${stopwatch.elapsedMilliseconds}ms',
      );
    } on ProviderRequestException catch (error) {
      inspirationError.value = _inspirationFailureMessage(error.kind);
      _logger.w(
        () =>
            '[GalleryController] Outfit inspiration failed reason=${error.kind.name}',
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

  void _startInspirationProgress() {
    _inspirationProgressTimer?.cancel();
    inspirationProgress.value = 0.03;
    _inspirationProgressCeiling = 0.31;
    _inspirationProgressTimer = Timer.periodic(
      const Duration(milliseconds: 650),
      (_) {
        if (!isInspirationLoading.value) return;
        final gap = _inspirationProgressCeiling - inspirationProgress.value;
        if (gap <= 0.001) return;
        inspirationProgress.value = min(
          _inspirationProgressCeiling,
          inspirationProgress.value + max(0.002, gap * 0.08),
        );
      },
    );
  }

  void _raiseInspirationProgress({
    required double value,
    required double ceiling,
  }) {
    inspirationProgress.value = max(
      inspirationProgress.value,
      value.clamp(0.0, 1.0).toDouble(),
    );
    _inspirationProgressCeiling = max(
      _inspirationProgressCeiling,
      ceiling.clamp(0.0, 1.0).toDouble(),
    );
  }

  void showInspiration(int index) {
    if (inspirationResults.isEmpty) return;
    final selected = index.clamp(0, inspirationResults.length - 1).toInt();
    inspirationIndex.value = selected;
    inspirationResult.value = inspirationResults[selected];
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

  Future<List<SelectedPhoto>> _loadInspirationReferencePhotos(
    List<CatalogAsset> references,
    int maximum,
  ) async {
    if (maximum <= 0) return const [];
    final photos = <SelectedPhoto>[];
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
      } catch (error) {
        _logger.w(
          () =>
              '[GalleryController] Outfit reference image unavailable error=${error.runtimeType}',
        );
      }
    }
    return photos;
  }

  String _buildInspirationPrompt(List<CatalogAsset> references) {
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
    if (isEnglish) {
      return [
        'Create one cohesive, full-body fashion outfit reference image, not a collage.',
        if (portrait != null) 'Model reference from the library: $portrait.',
        if (outfit != null) 'Clothing reference from the library: $outfit.',
        if (pose != null) 'Pose reference from the library: $pose.',
        'Combine the references into a complete, tasteful contemporary look. Show the entire outfit clearly, including footwear, with one adult model in a natural pose and a clean editorial background. Keep garment details realistic and well-defined.',
      ].join(' ');
    }
    return [
      '生成一张完整、连贯的全身穿搭参考图，不要拼贴或多格画面。',
      if (portrait != null) '素材库人像参考：$portrait。',
      if (outfit != null) '素材库服装参考：$outfit。',
      if (pose != null) '素材库姿势参考：$pose。',
      '将这些参考组合成一套得体、现代的完整造型。画面中只出现一位成年模特，使用自然姿势和简洁的时尚编辑背景；完整展示上衣、下装及鞋履，服装细节清楚真实。',
    ].join(' ');
  }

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

  Future<void> _loadLocalState() async {
    try {
      favorites.assignAll(await _stateRepository.loadFavorites());
      recentIds.assignAll(await _stateRepository.loadRecentIds());
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Local catalog state load failed error=${error.runtimeType}',
      );
    }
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
    GalleryCategory.portrait => 0,
    _ =>
      (showAdultContent.value ? 1 : 0) +
          (selectedPoseSource.value == PoseSourceFilter.standard ? 0 : 1) +
          selectedPoseCategories.length,
  };

  void applyPoseFilter({
    required PoseSourceFilter source,
    required Set<PoseCategoryFilter> categories,
  }) {
    selectedPoseSource.value = source;
    selectedPoseCategories.assignAll(categories);
    libraryVisibleLimits['pose'] = pageSize;
  }

  void resetPoseFilter() {
    applyPoseFilter(source: PoseSourceFilter.standard, categories: const {});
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

  void selectAngle(String assetId, int index) {
    selectedAngleIndices[assetId] = index;
  }

  int selectedAngleIndexFor(CatalogAsset asset) {
    if (asset.angles.isEmpty) return 0;
    return (selectedAngleIndices[asset.id] ?? 0)
        .clamp(0, asset.angles.length - 1)
        .toInt();
  }

  String imageUrlFor(CatalogAsset asset) {
    if (asset.angles.isEmpty) return asset.imageUrl;
    final index = selectedAngleIndexFor(asset);
    return asset.angles[index].imageUrl;
  }

  String thumbnailUrlFor(CatalogAsset asset) {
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
    // PoseWear does not provide portrait framing or gender facets. Show the
    // complete portrait catalog instead of filtering on guessed metadata.
    if (category == GalleryCategory.portrait) return true;

    if (category == GalleryCategory.outfit ||
        category == GalleryCategory.animated) {
      final gender = selectedOutfitGender.value;
      if (gender != null && asset.gender != gender) return false;
      if (selectedOutfitCategories.isEmpty) return true;
      return selectedOutfitCategories.any(
        (filter) => _matchesOutfitCategory(asset.tags, filter),
      );
    }

    final sourceMatches = switch (selectedPoseSource.value) {
      PoseSourceFilter.all => true,
      PoseSourceFilter.standard => asset.category == GalleryCategory.pose,
      PoseSourceFilter.deep => asset.category == GalleryCategory.deepPose,
    };
    if (!sourceMatches) return false;
    if (selectedPoseCategories.isEmpty) return true;
    return selectedPoseCategories.any(
      (filter) => _matchesPoseCategory(asset.tags, filter),
    );
  }

  // Only exact values emitted by the upstream manifests are accepted here.
  // Titles and prompts are never treated as classification metadata.
  bool _matchesPoseCategory(List<String> tags, PoseCategoryFilter category) {
    final terms = switch (category) {
      PoseCategoryFilter.standing => const {'站姿'},
      PoseCategoryFilter.sitting => const {'坐姿', '侧坐·鸭子坐'},
      PoseCategoryFilter.duo => const {'双人互动'},
    };
    return tags.any(terms.contains);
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

  void togglePromptMix(CatalogAsset asset) {
    if (promptMixIds.contains(asset.id)) {
      promptMixIds.remove(asset.id);
    } else {
      promptMixIds.add(asset.id);
    }
  }

  void useCombinedPrompts() {
    final selected = assets
        .where((asset) => promptMixIds.contains(asset.id))
        .toList(growable: false);
    if (selected.isEmpty) return;
    final prompt = selected.map((asset) => asset.prompt).join('\n');
    Get.find<StudioController>().usePrompt(prompt);
    Get.toNamed<void>(AppRoutes.studio);
  }

  List<CatalogAsset> get favoriteAssets {
    final ids = favorites.toSet();
    return assets.where((asset) => ids.contains(asset.id)).toList();
  }

  List<CatalogAsset> get recentAssets {
    final byId = {for (final asset in assets) asset.id: asset};
    return [for (final id in recentIds) ?byId[id]];
  }

  CatalogAsset? assetById(String id) {
    for (final asset in assets) {
      if (asset.id == id) return asset;
    }
    return null;
  }

  bool isFavorite(CatalogAsset asset) => favorites.contains(asset.id);

  Future<void> toggleFavorite(CatalogAsset asset) async {
    if (favorites.contains(asset.id)) {
      favorites.remove(asset.id);
    } else {
      favorites.add(asset.id);
    }
    try {
      await _stateRepository.saveFavorites(favorites.toSet());
      _logger.i(
        () =>
            '[GalleryController] Favorite changed asset=${asset.id} saved=${favorites.contains(asset.id)}',
      );
    } catch (error) {
      _logger.e(
        () =>
            '[GalleryController] Favorite save failed error=${error.runtimeType}',
      );
    }
  }

  Future<void> recordViewed(CatalogAsset asset) async {
    recentIds.remove(asset.id);
    recentIds.insert(0, asset.id);
    if (recentIds.length > 50) recentIds.removeRange(50, recentIds.length);
    try {
      await _stateRepository.saveRecentIds(recentIds.toList());
    } catch (error) {
      _logger.w(
        () =>
            '[GalleryController] Recent view save failed error=${error.runtimeType}',
      );
    }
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
