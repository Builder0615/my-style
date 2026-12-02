import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:photo_view/photo_view.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/core/app/routes/app_routes.dart';
import 'package:posewear/features/gallery/controllers/gallery_controller.dart';
import 'package:posewear/features/gallery/domain/catalog_asset.dart';
import 'package:posewear/features/gallery/domain/catalog_repository.dart';
import 'package:posewear/features/gallery/domain/library_filter.dart';
import 'package:posewear/features/gallery/presentation/catalog_asset_card.dart';
import 'package:posewear/features/gallery/presentation/gallery_detail_page.dart';
import 'package:posewear/features/gallery/presentation/gallery_page.dart';
import 'package:posewear/features/gallery/presentation/gallery_search_page.dart';
import 'package:posewear/features/gallery/presentation/material_library_page.dart';
import 'package:posewear/core/design_system/posewear_icons.dart';
import 'package:posewear/features/settings/controllers/provider_settings_controller.dart';
import 'package:posewear/features/settings/domain/provider_model.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';
import 'package:posewear/features/settings/domain/provider_repository.dart';
import 'package:posewear/features/studio/domain/background_removal_service.dart';
import 'package:posewear/features/studio/domain/generation_gateway.dart';
import 'package:posewear/features/studio/domain/generation_types.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  testWidgets('offers provider setup only when no provider is configured', (
    tester,
  ) async {
    final harness = _GalleryHarness();
    harness.register();
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    expect(find.text('开启你的穿搭灵感'), findsOneWidget);
    expect(find.text('添加 AI 服务商，生成今日搭配。'), findsOneWidget);
    expect(find.text('添加 AI 服务商'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hides provider setup action when a provider already exists', (
    tester,
  ) async {
    final harness = _GalleryHarness(profiles: [_configuredButNotReady]);
    harness.register();
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    expect(find.text('AI 服务暂不可用'), findsOneWidget);
    expect(find.text('检查模型与密钥。'), findsOneWidget);
    expect(find.text('添加 AI 服务商'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses the image generation placeholder while inspiration runs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = _GalleryHarness();
    harness.register();
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    harness.galleryController.inspirationProgress.value = 0.41;
    harness.galleryController.inspirationReferences.assignAll([
      _multiAnglePose,
    ]);
    harness.galleryController.isInspirationLoading.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.byKey(const ValueKey('gallery-generation-placeholder')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('image-generation-placeholder-grid')),
      findsOneWidget,
    );
    expect(find.text('41%'), findsOneWidget);
    expect(find.bySemanticsLabel('图像生成预估进度'), findsOneWidget);
    expect(find.text('正在根据素材库生成一套穿搭…'), findsOneWidget);
    expect(find.text('本次搭配参考素材'), findsOneWidget);
    expect(find.text('自然站姿 · 多角度'), findsOneWidget);
    expect(find.text('用这套搭配试穿'), findsOneWidget);
    expect(find.text('再生成一套'), findsOneWidget);
    expect(find.byType(TSkeleton), findsNothing);
    final tryOnButton = tester.widget<TButton>(
      find.ancestor(of: find.text('用这套搭配试穿'), matching: find.byType(TButton)),
    );
    final regenerateButton = tester.widget<TButton>(
      find.ancestor(of: find.text('再生成一套'), matching: find.byType(TButton)),
    );
    expect(tryOnButton.onPressed, isNull);
    expect(regenerateButton.onPressed, isNull);
    expect(tester.takeException(), isNull);

    harness.galleryController.isInspirationLoading.value = false;
    await tester.pump();
  });

  test('starts three independent inspiration requests immediately', () async {
    final gateway = _ControlledGenerationGateway();
    final controller = GalleryController(
      catalogRepository: _CatalogRepository(const [
        _springOutfit,
        _standingPose,
        _portraitAsset,
      ]),
      providerRepository: _ProviderRepository(const [_readyProvider]),
      generationGateway: gateway,
      logger: Logger(level: Level.off),
    );
    await controller.ensureCatalogLoaded();

    final generation = controller.openInspiration();
    await _waitFor(() => gateway.calls == 3);

    expect(controller.inspirationResults, hasLength(3));
    expect(
      controller.inspirationResults.whereType<GenerationResult>(),
      isEmpty,
    );
    expect(controller.inspirationProgresses, everyElement(lessThan(1)));
    expect(controller.inspirationReferenceSets, hasLength(3));
    expect(gateway.prompts, hasLength(3));
    expect(gateway.prompts, everyElement(contains('人物图只决定面部身份')));
    expect(gateway.prompts, everyElement(contains('姿势图控制身体朝向')));
    expect(gateway.prompts, everyElement(contains('服装图控制廓形')));
    expect(gateway.prompts, everyElement(contains('带 Alpha 通道的完全透明背景')));

    gateway.completeNext();
    await _waitFor(() => controller.inspirationResults[0] != null);
    expect(controller.inspirationProgresses[0], 1);
    expect(controller.inspirationResults.skip(1), everyElement(isNull));

    gateway.completeNext();
    gateway.completeNext();
    await generation;

    expect(
      controller.inspirationResults.whereType<GenerationResult>(),
      hasLength(3),
    );
    expect(controller.inspirationProgress.value, 1);
    expect(controller.isInspirationLoading.value, isFalse);
  });

  test(
    'starts a fresh inspiration run when the app controller initializes',
    () async {
      final gateway = _ControlledGenerationGateway();
      final controller = GalleryController(
        catalogRepository: _CatalogRepository(const [
          _springOutfit,
          _standingPose,
          _portraitAsset,
        ]),
        providerRepository: _ProviderRepository(const [_readyProvider]),
        generationGateway: gateway,
        logger: Logger(level: Level.off),
      );
      Get.put<GalleryController>(controller);

      await _waitFor(() => gateway.calls == 3);
      expect(controller.inspirationResults, hasLength(3));
      expect(
        controller.inspirationResults.whereType<GenerationResult>(),
        isEmpty,
      );

      gateway.completeNext();
      gateway.completeNext();
      gateway.completeNext();
      await _waitFor(() => controller.isInspirationLoading.value == false);
    },
  );

  test('removes inspiration backgrounds locally after generation', () async {
    final service = _FakeBackgroundRemovalService();
    final controller = GalleryController(
      catalogRepository: _CatalogRepository(const [
        _springOutfit,
        _standingPose,
        _portraitAsset,
      ]),
      providerRepository: _ProviderRepository(const [_readyProvider]),
      generationGateway: _GenerationGateway(),
      backgroundRemovalService: service,
      logger: Logger(level: Level.off),
    );
    await controller.ensureCatalogLoaded();

    await controller.openInspiration();

    expect(service.calls, 3);
    expect(
      controller.inspirationResults.whereType<GenerationResult>(),
      everyElement(
        isA<GenerationResult>()
            .having((result) => result.mimeType, 'mimeType', 'image/png')
            .having(
              (result) => result.bytes,
              'bytes',
              orderedEquals(_cutoutPng),
            ),
      ),
    );
  });

  test(
    'uses enabled default models and optimizes each inspiration look',
    () async {
      final logger = Logger(level: Level.off);
      final providerRepository = _ProviderRepository(const [_routingProvider]);
      final settings = ProviderSettingsController(providerRepository, logger);
      await settings.load();
      await settings.setPromptOptimizationEnabled(true);
      expect(settings.isPromptOptimizationActive, isTrue);

      final gateway = _PromptAwareGateway();
      final controller = GalleryController(
        catalogRepository: _CatalogRepository(const [
          _springOutfit,
          _standingPose,
          _portraitAsset,
        ]),
        providerRepository: providerRepository,
        generationGateway: gateway,
        providerSettings: settings,
        promptOptimizationGateway: gateway,
        logger: logger,
      );
      await controller.ensureCatalogLoaded();

      await controller.openInspiration();

      expect(gateway.optimizationCalls, 3);
      expect(gateway.generationCalls, 3);
      expect(gateway.optimizedPrompts, hasLength(3));
      expect(
        gateway.generationPrompts,
        everyElement(_PromptAwareGateway.optimizedPrompt),
      );
      expect(
        controller.inspirationResults.whereType<GenerationResult>(),
        hasLength(3),
      );
    },
  );

  test(
    'optimizes text-only inspiration prompts when no references attach',
    () async {
      final logger = Logger(level: Level.off);
      final providerRepository = _ProviderRepository(const [_routingProvider]);
      final settings = ProviderSettingsController(providerRepository, logger);
      await settings.load();
      await settings.setPromptOptimizationEnabled(true);

      final gateway = _PromptAwareGateway(maximumReferences: 0);
      final controller = GalleryController(
        catalogRepository: _CatalogRepository(const [
          _springOutfit,
          _standingPose,
          _portraitAsset,
        ]),
        providerRepository: providerRepository,
        generationGateway: gateway,
        providerSettings: settings,
        promptOptimizationGateway: gateway,
        logger: logger,
      );
      await controller.ensureCatalogLoaded();

      await controller.openInspiration();

      expect(gateway.optimizationCalls, 3);
      expect(gateway.lastOptimizationPhotoCount, 0);
      expect(
        gateway.generationPrompts,
        everyElement(_PromptAwareGateway.optimizedPrompt),
      );
    },
  );

  testWidgets('shows a swipeable three-page placeholder while looks load', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final gateway = _ControlledGenerationGateway();
    final controller = GalleryController(
      catalogRepository: _CatalogRepository(const [
        _springOutfit,
        _standingPose,
        _portraitAsset,
      ]),
      providerRepository: _ProviderRepository(const [_readyProvider]),
      generationGateway: gateway,
      logger: Logger(level: Level.off),
    );
    Get.put<GalleryController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('zh', 'CN'),
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: const GalleryPage(),
      ),
    );
    for (var attempt = 0; attempt < 20 && gateway.calls < 3; attempt++) {
      await tester.pump();
    }
    expect(gateway.calls, 3);
    await tester.pump();

    final pageView = tester.widget<PageView>(find.byType(PageView));
    expect(pageView.childrenDelegate.estimatedChildCount, 3);
    expect(
      find.byKey(const ValueKey('gallery-generation-placeholder-0')),
      findsOneWidget,
    );
    final previous = find.byKey(const ValueKey('inspiration-previous'));
    final next = find.byKey(const ValueKey('inspiration-next'));
    expect(previous, findsOneWidget);
    expect(next, findsOneWidget);
    expect(tester.widget<TButton>(previous).shape, TButtonShape.circle);
    expect(tester.widget<TButton>(next).shape, TButtonShape.circle);
    expect(tester.getSize(next), const Size.square(44));
    expect(
      tester.getCenter(next).dy,
      closeTo(tester.getCenter(find.byType(PageView)).dy, 0.6),
    );

    await tester.tap(next);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.inspirationIndex.value, 1);
    expect(
      find.byKey(const ValueKey('gallery-generation-placeholder-1')),
      findsOneWidget,
    );

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.inspirationIndex.value, 2);

    gateway.completeNext();
    gateway.completeNext();
    gateway.completeNext();
    await tester.pump();
    await tester.pump();
    expect(controller.isInspirationLoading.value, isFalse);
    await tester.pump();
    expect(
      controller.inspirationResults.whereType<GenerationResult>(),
      hasLength(3),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the simplified transparent inspiration carousel', (
    tester,
  ) async {
    final harness = _GalleryHarness(
      profiles: [_readyProvider],
      catalogAssets: const [_springOutfit, _standingPose, _portraitAsset],
    );
    harness.register();
    await tester.pumpWidget(harness.app());
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }

    expect(find.text('AI 穿搭灵感'), findsNothing);
    expect(find.text('完整造型参考'), findsNothing);
    expect(find.text('1 / 3'), findsOneWidget);
    final canvas = tester.widget<ColoredBox>(
      find.byKey(const ValueKey('inspiration-transparent-canvas')),
    );
    expect(canvas.color, Colors.transparent);
    expect(find.text('添加 AI 服务商'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('inspiration-result-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('posewear-image-viewer')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('posewear-image-viewer')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'aligns the new inspiration icons with their labels and spacing',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final harness = _GalleryHarness(
        profiles: [_readyProvider],
        catalogAssets: const [_springOutfit, _standingPose, _portraitAsset],
      );
      harness.register();
      await tester.pumpWidget(harness.app());
      for (
        var attempt = 0;
        attempt < 20 &&
            harness.galleryController.inspirationResults
                    .whereType<GenerationResult>()
                    .length <
                3;
        attempt++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        harness.galleryController.inspirationResults
            .whereType<GenerationResult>(),
        hasLength(3),
      );

      final tryOnButton = find.ancestor(
        of: find.text('用这套搭配试穿'),
        matching: find.byType(TButton),
      );
      final regenerateButton = find.ancestor(
        of: find.text('再生成一套'),
        matching: find.byType(TButton),
      );
      final tryOnIcon = find.descendant(
        of: tryOnButton,
        matching: find.byType(PoseWearGlyph),
      );
      final regenerateIcon = find.descendant(
        of: regenerateButton,
        matching: find.byType(PoseWearGlyph),
      );
      expect(tryOnIcon, findsOneWidget);
      expect(regenerateIcon, findsOneWidget);
      expect(
        tester.getCenter(tryOnIcon).dy,
        closeTo(tester.getCenter(find.text('用这套搭配试穿')).dy, 0.6),
      );
      expect(
        tester.getCenter(regenerateIcon).dy,
        closeTo(tester.getCenter(find.text('再生成一套')).dy, 0.6),
      );

      final referenceList = find.byType(ListView);
      expect(referenceList, findsOneWidget);
      expect(
        tester.getTopLeft(tryOnButton).dy -
            tester.getBottomLeft(referenceList).dy,
        greaterThanOrEqualTo(17),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders portrait card without reactive angle state', (
    tester,
  ) async {
    final harness = _GalleryHarness();
    harness.register();
    await tester.pumpWidget(
      harness.app(
        home: CatalogAssetCard(asset: _portraitAsset, onTap: () {}),
      ),
    );
    await tester.pump();

    expect(find.text('人像参考'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('portrait library exposes metadata-backed facets and counts', (
    tester,
  ) async {
    final harness = _GalleryHarness(
      catalogAssets: [_portraitAsset, _malePortraitAsset],
    );
    harness.register();
    harness.galleryController.selectedCategory.value = GalleryCategory.portrait;

    await tester.pumpWidget(harness.app(home: const MaterialLibraryPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text('共 2 项素材'), findsOneWidget);
    expect(find.text('人像参考'), findsOneWidget);
    expect(find.text('男性参考'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('library-filter-button-portrait')),
      findsOneWidget,
    );
    final portraitFilterFinder = find.byKey(
      const ValueKey('library-filter-button-portrait'),
    );
    final portraitFilter = tester.widget<TButton>(portraitFilterFinder);
    expect(portraitFilter.onPressed, isNotNull);
    final portraitFilterGlyph = tester.widget<PoseWearGlyph>(
      find.byKey(const ValueKey('library-filter-glyph-portrait')),
    );
    expect(portraitFilterGlyph.size, 18);
    expect(
      tester.getTopLeft(find.text('共 2 项素材')).dy -
          tester.getBottomLeft(portraitFilterFinder).dy,
      greaterThanOrEqualTo(20),
    );

    await tester.tap(portraitFilterFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('参考分区'), findsOneWidget);
    expect(find.text('发长'), findsOneWidget);
    expect(find.text('发型'), findsOneWidget);
    expect(find.textContaining('正脸参考 (1)'), findsOneWidget);
    expect(find.textContaining('造型氛围 (1)'), findsOneWidget);
    expect(find.textContaining('短发 (1)'), findsOneWidget);
    expect(find.textContaining('中发 (1)'), findsOneWidget);
    expect(find.textContaining('热门 (1)'), findsOneWidget);

    await tester.tap(find.textContaining('正脸参考 (1)'));
    await tester.pump();
    await tester.tap(find.textContaining('短发 (1)'));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('filter-portrait-popular')),
    );
    await tester.tap(find.byKey(const ValueKey('filter-portrait-popular')));
    await tester.ensureVisible(find.text('完成'));
    await tester.tap(find.text('完成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(harness.galleryController.selectedPortraitSection.value, '正脸');
    expect(harness.galleryController.selectedPortraitHairLength.value, '短发');
    expect(harness.galleryController.showPopularPortraitsOnly.value, isTrue);
    expect(
      harness.galleryController
          .filteredAssetsFor(GalleryCategory.portrait)
          .map((asset) => asset.id),
      ['portrait-reference'],
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'gallery search icon hero enters the field without a first-frame overflow',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final harness = _GalleryHarness();
      harness.register();
      await tester.pumpWidget(harness.app(home: const MaterialLibraryPage()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final sourceHero = find.byWidgetPredicate(
        (widget) => widget is Hero && widget.tag == GallerySearchPage.heroTag,
      );
      expect(sourceHero, findsOneWidget);
      expect(tester.getSize(sourceHero), const Size.square(20));

      await tester.tap(sourceHero);
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.byType(GallerySearchPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'outfit filters use exact upstream metadata and separate genders',
    () async {
      final harness = _GalleryHarness(
        catalogAssets: [
          _springOutfit,
          _summerOutfit,
          _springMaleOutfit,
          _untaggedOutfit,
        ],
      );
      harness.register();
      await harness.galleryController.ensureCatalogLoaded();

      harness.galleryController.applyOutfitFilter(
        gender: CatalogGender.female,
        categories: const {OutfitCategoryFilter.spring},
      );

      expect(
        harness.galleryController
            .filteredAssetsFor(GalleryCategory.outfit)
            .map((asset) => asset.id),
        ['female-spring-outfit'],
      );

      harness.galleryController.applyOutfitFilter(
        gender: CatalogGender.male,
        categories: const {OutfitCategoryFilter.spring},
      );

      expect(
        harness.galleryController
            .filteredAssetsFor(GalleryCategory.outfit)
            .map((asset) => asset.id),
        ['male-spring-outfit'],
      );
    },
  );

  test(
    'pose filters merge render modes and use exact metadata facets',
    () async {
      final harness = _GalleryHarness(
        catalogAssets: [_standingPose, _sittingDeepPose, _duoPose],
      );
      harness.register();
      await harness.galleryController.ensureCatalogLoaded();

      expect(
        harness.galleryController
            .filteredAssetsFor(GalleryCategory.pose)
            .map((asset) => asset.id),
        ['standing-pose', 'sitting-deep-pose'],
      );

      harness.galleryController.applyPoseFilter(
        render: PoseRenderFilter.model,
        line: '全身·标准',
        category: '坐姿',
        angle: '俯视',
      );
      expect(
        harness.galleryController
            .filteredAssetsFor(GalleryCategory.pose)
            .map((asset) => asset.id),
        ['sitting-deep-pose'],
      );
      expect(
        harness.galleryController.imageUrlFor(_sittingDeepPose),
        'https://images.example.com/sitting-front.webp',
      );

      harness.galleryController.applyPoseFilter(
        render: PoseRenderFilter.depth,
        line: '全身·标准',
        category: '坐姿',
        angle: '俯视',
      );
      expect(
        harness.galleryController
            .filteredAssetsFor(GalleryCategory.pose)
            .map((asset) => asset.id),
        ['sitting-deep-pose'],
      );
      expect(
        harness.galleryController.imageUrlFor(_sittingDeepPose),
        'https://images.example.com/sitting-depth.webp',
      );
    },
  );

  test(
    'filter choices expose metadata counts and respect other facets',
    () async {
      final harness = _GalleryHarness(
        catalogAssets: [
          _standingPose,
          _sittingDeepPose,
          _duoPose,
          _portraitAsset,
          _malePortraitAsset,
        ],
      );
      harness.register();
      await harness.galleryController.ensureCatalogLoaded();

      final lineOptions = harness.galleryController.poseLineOptions(
        includeAdult: false,
        render: PoseRenderFilter.model,
      );
      expect(
        lineOptions.singleWhere((option) => option.value == '全身·标准').count,
        2,
      );
      expect(
        lineOptions.singleWhere((option) => option.value == '双人互动').count,
        0,
      );

      final categoryOptions = harness.galleryController.poseCategoryOptions(
        includeAdult: false,
        render: PoseRenderFilter.model,
        line: '全身·标准',
      );
      expect(
        categoryOptions.singleWhere((option) => option.value == '站姿').count,
        1,
      );
      expect(
        categoryOptions.singleWhere((option) => option.value == '坐姿').count,
        1,
      );

      final portraitSections = harness.galleryController.portraitSectionOptions(
        includeAdult: false,
      );
      expect(
        portraitSections.singleWhere((option) => option.value == '正脸').count,
        1,
      );
      expect(
        portraitSections.singleWhere((option) => option.value == '生活照').count,
        1,
      );
    },
  );

  testWidgets(
    'pose filter opens from its anchor and replaces the facet strip',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final harness = _GalleryHarness(
        catalogAssets: [_standingPose, _sittingDeepPose, _duoPose],
      );
      harness.register();
      await tester.pumpWidget(harness.app(home: const MaterialLibraryPage()));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byKey(const ValueKey('library-facets-pose')), findsNothing);
      expect(find.text('18+ 内容'), findsNothing);
      expect(
        find.byKey(const ValueKey('library-filter-button-pose')),
        findsOneWidget,
      );
      expect(
        tester.widget<TPopoverAnchor>(find.byType(TPopoverAnchor)).showArrow,
        isFalse,
      );

      await tester.tap(
        find.byKey(const ValueKey('library-filter-button-pose')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('筛选'), findsOneWidget);
      expect(find.text('显示模式'), findsOneWidget);
      expect(find.text('姿势体系'), findsOneWidget);
      expect(find.text('动作分类'), findsOneWidget);
      expect(find.text('拍摄视角'), findsOneWidget);
      expect(find.text('性别'), findsNothing);
      expect(find.text('18+ 内容'), findsOneWidget);
      expect(find.textContaining('白模图 ('), findsOneWidget);
      expect(find.textContaining('深度图 ('), findsOneWidget);
      expect(find.textContaining('全身单人・标准系 (2)'), findsOneWidget);

      await tester.tap(find.textContaining('深度图 ('));
      await tester.tap(find.byKey(const ValueKey('filter-pose-line-全身·标准')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('filter-pose-category-坐姿')));
      await tester.ensureVisible(
        find.byKey(const ValueKey('filter-pose-angle-俯视')),
      );
      await tester.tap(find.byKey(const ValueKey('filter-pose-angle-俯视')));
      await tester.ensureVisible(
        find.byKey(const ValueKey('filter-adult-content')),
      );
      await tester.tap(find.byKey(const ValueKey('filter-adult-content')));
      await tester.ensureVisible(find.text('完成'));
      await tester.tap(find.text('完成'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('筛选'), findsNothing);
      expect(
        harness.galleryController.selectedPoseRender.value,
        PoseRenderFilter.depth,
      );
      expect(harness.galleryController.selectedPoseLine.value, '全身·标准');
      expect(harness.galleryController.selectedPoseCategory.value, '坐姿');
      expect(harness.galleryController.selectedPoseAngle.value, '俯视');
      expect(harness.galleryController.showAdultContent.value, isTrue);
      final badge = find.byKey(const ValueKey('library-filter-active-badge'));
      expect(badge, findsOneWidget);
      expect(
        find.descendant(of: badge, matching: find.text('5')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('outfit filter provides gender and category choices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = _GalleryHarness(
      catalogAssets: [_springOutfit, _springMaleOutfit],
    );
    harness.register();
    await tester.pumpWidget(harness.app(home: const MaterialLibraryPage()));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('服装'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.byKey(const ValueKey('library-filter-button-outfit')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('性别'), findsOneWidget);
    expect(find.text('分类'), findsOneWidget);
    expect(find.text('姿势分类'), findsNothing);
    expect(find.text('18+ 内容'), findsOneWidget);

    await tester.tap(find.textContaining('男装 ('));
    await tester.tap(find.textContaining('春季 ('));
    await tester.ensureVisible(find.text('完成'));
    await tester.tap(find.text('完成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('筛选'), findsNothing);
    expect(
      harness.galleryController.selectedOutfitGender.value,
      CatalogGender.male,
    );
    expect(harness.galleryController.selectedOutfitCategories, {
      OutfitCategoryFilter.spring,
    });
    expect(
      find.byKey(const ValueKey('library-filter-active-badge')),
      findsOneWidget,
    );
    expect(find.text('2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('library tabs use dedicated full-size empty illustrations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = _GalleryHarness();
    harness.register();
    await tester.pumpWidget(harness.app(home: const MaterialLibraryPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('这里还没有姿势素材'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearArtwork &&
            widget.asset.path.endsWith('library_empty_pose.webp') &&
            widget.size == 202,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('服装'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearArtwork &&
            widget.asset.path.endsWith('library_empty_outfit.webp'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('人像'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearArtwork &&
            widget.asset.path.endsWith('library_empty_portrait.webp'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('asset detail supports angle carousel and fullscreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = _GalleryHarness(catalogAssets: [_multiAnglePose]);
    harness.register();
    await tester.pumpWidget(
      harness.app(home: const GalleryDetailPage(assetId: 'multi-angle-pose')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('姿势详情'), findsOneWidget);
    expect(find.text('正面'), findsAtLeastNWidgets(1));
    expect(find.text('侧面'), findsOneWidget);
    expect(find.text('背面'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    final useButton = tester.widget<TButton>(
      find.ancestor(of: find.text('带入试穿'), matching: find.byType(TButton)),
    );
    expect(useButton.icon, isNull);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearGlyph &&
            widget.asset.path.endsWith('favorite_empty.webp'),
      ),
      findsNothing,
    );

    await tester.tap(find.text('侧面'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(harness.galleryController.selectedAngleIndexFor(_multiAnglePose), 1);
    expect(find.text('2/3'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearGlyph &&
            widget.asset.path.endsWith('fullscreen.webp'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final viewerPage = find.byKey(const ValueKey('posewear-image-viewer'));
    expect(viewerPage, findsOneWidget);

    expect(
      find.byKey(const ValueKey('posewear-image-photo-view-gallery')),
      findsOneWidget,
    );
    final visiblePhotoView = find.byType(PhotoView).hitTestable();
    expect(visiblePhotoView, findsOneWidget);
    final photoView = tester.widget<PhotoView>(visiblePhotoView);
    final photoController = photoView.controller! as PhotoViewController;
    final initialScale = photoController.scale;
    expect(initialScale, isNotNull);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearGlyph && widget.asset.path.endsWith('close.webp'),
      ),
      findsNothing,
    );

    final viewerCenter = tester.getCenter(visiblePhotoView);
    final firstFinger = await tester.startGesture(
      viewerCenter - const Offset(30, 0),
      pointer: 1,
    );
    final secondFinger = await tester.startGesture(
      viewerCenter + const Offset(30, 0),
      pointer: 2,
    );
    await tester.pump(const Duration(milliseconds: 16));
    await firstFinger.moveTo(
      viewerCenter - const Offset(70, 0),
      timeStamp: const Duration(milliseconds: 32),
    );
    await secondFinger.moveTo(
      viewerCenter + const Offset(70, 0),
      timeStamp: const Duration(milliseconds: 32),
    );
    await tester.pump(const Duration(milliseconds: 32));
    await firstFinger.moveTo(
      viewerCenter - const Offset(110, 0),
      timeStamp: const Duration(milliseconds: 64),
    );
    await secondFinger.moveTo(
      viewerCenter + const Offset(110, 0),
      timeStamp: const Duration(milliseconds: 64),
    );
    await tester.pump(const Duration(milliseconds: 32));
    await firstFinger.up();
    await secondFinger.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(photoController.scale, greaterThan(initialScale!));
    expect(viewerPage, findsOneWidget);

    await tester.tapAt(viewerCenter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('posewear-image-viewer')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

const _multiAnglePose = CatalogAsset(
  id: 'multi-angle-pose',
  titleZh: '自然站姿 · 多角度',
  titleEn: 'Natural stance · multiple angles',
  category: GalleryCategory.pose,
  categoryLabelZh: '姿势',
  categoryLabelEn: 'Pose',
  promptZh: '成年女性，自然站姿，双臂放松。',
  promptEn: 'Adult woman in a relaxed natural standing pose.',
  thumbnailUrl: 'https://images.example.com/pose-front-thumb.webp',
  imageUrl: 'https://images.example.com/pose-front.webp',
  sourceUrl: 'https://example.com/pose',
  author: 'Test author',
  license: 'Test license',
  attribution: 'PoseWear',
  isAdult: false,
  poseNumber: 'P001',
  poseLine: '全身·标准',
  poseCategory: '站姿',
  poseMediaByRender: {
    CatalogPoseRenderMode.model: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/pose-front-thumb.webp',
      imageUrl: 'https://images.example.com/pose-front.webp',
      angles: [
        CatalogAngle(
          titleZh: '正面',
          titleEn: 'Front',
          thumbnailUrl: 'https://images.example.com/pose-front-thumb.webp',
          imageUrl: 'https://images.example.com/pose-front.webp',
        ),
        CatalogAngle(
          titleZh: '侧面',
          titleEn: 'Side',
          thumbnailUrl: 'https://images.example.com/pose-side-thumb.webp',
          imageUrl: 'https://images.example.com/pose-side.webp',
        ),
        CatalogAngle(
          titleZh: '背面',
          titleEn: 'Back',
          thumbnailUrl: 'https://images.example.com/pose-back-thumb.webp',
          imageUrl: 'https://images.example.com/pose-back.webp',
        ),
      ],
    ),
    CatalogPoseRenderMode.depth: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/pose-depth-front-thumb.webp',
      imageUrl: 'https://images.example.com/pose-depth-front.webp',
      angles: [
        CatalogAngle(
          titleZh: '正面',
          titleEn: 'Front',
          thumbnailUrl:
              'https://images.example.com/pose-depth-front-thumb.webp',
          imageUrl: 'https://images.example.com/pose-depth-front.webp',
        ),
        CatalogAngle(
          titleZh: '侧面',
          titleEn: 'Side',
          thumbnailUrl: 'https://images.example.com/pose-depth-side-thumb.webp',
          imageUrl: 'https://images.example.com/pose-depth-side.webp',
        ),
        CatalogAngle(
          titleZh: '背面',
          titleEn: 'Back',
          thumbnailUrl: 'https://images.example.com/pose-depth-back-thumb.webp',
          imageUrl: 'https://images.example.com/pose-depth-back.webp',
        ),
      ],
    ),
  },
  tags: ['全身·标准', '站姿', '正面'],
  angles: [
    CatalogAngle(
      titleZh: '正面',
      titleEn: 'Front',
      thumbnailUrl: 'https://images.example.com/pose-front-thumb.webp',
      imageUrl: 'https://images.example.com/pose-front.webp',
    ),
    CatalogAngle(
      titleZh: '侧面',
      titleEn: 'Side',
      thumbnailUrl: 'https://images.example.com/pose-side-thumb.webp',
      imageUrl: 'https://images.example.com/pose-side.webp',
    ),
    CatalogAngle(
      titleZh: '背面',
      titleEn: 'Back',
      thumbnailUrl: 'https://images.example.com/pose-back-thumb.webp',
      imageUrl: 'https://images.example.com/pose-back.webp',
    ),
  ],
);

const _portraitAsset = CatalogAsset(
  id: 'portrait-reference',
  titleZh: '人像参考',
  titleEn: 'Portrait reference',
  category: GalleryCategory.portrait,
  categoryLabelZh: '人像',
  categoryLabelEn: 'Portrait',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/portrait-thumb.webp',
  imageUrl: 'https://images.example.com/portrait.webp',
  sourceUrl: 'https://example.com/portrait',
  author: 'Test author',
  license: 'CC0',
  attribution: '',
  isAdult: false,
  portraitSection: '正脸',
  portraitHairLength: '短发',
  portraitHairStyle: '标准基础款',
  isPopular: true,
  tags: ['正脸', '短发', '标准基础款', '热门'],
);

const _malePortraitAsset = CatalogAsset(
  id: 'portrait-reference-male',
  titleZh: '男性参考',
  titleEn: 'Portrait reference B',
  category: GalleryCategory.portrait,
  categoryLabelZh: '人像',
  categoryLabelEn: 'Portrait',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/portrait-male-thumb.webp',
  imageUrl: 'https://images.example.com/portrait-male.webp',
  sourceUrl: 'https://example.com/portrait-male',
  author: 'Test author',
  license: 'CC0',
  attribution: '',
  isAdult: false,
  gender: CatalogGender.male,
  portraitSection: '生活照',
  portraitHairLength: '中长发',
  portraitHairStyle: '圆润短波波头',
  tags: ['生活照', '中长发', '圆润短波波头'],
);

const _springOutfit = CatalogAsset(
  id: 'female-spring-outfit',
  titleZh: '针织外套裙装',
  titleEn: 'Knit coat and dress',
  category: GalleryCategory.outfit,
  categoryLabelZh: '服装',
  categoryLabelEn: 'Outfit',
  promptZh: '针织外套裙装',
  promptEn: 'Knit coat and dress',
  thumbnailUrl: 'https://images.example.com/spring-thumb.webp',
  imageUrl: 'https://images.example.com/spring.webp',
  sourceUrl: 'https://example.com/spring',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: false,
  gender: CatalogGender.female,
  tags: ['春季', 'Spring'],
);

const _summerOutfit = CatalogAsset(
  id: 'female-summer-outfit',
  titleZh: '夏季衬衫',
  titleEn: 'Summer shirt',
  category: GalleryCategory.outfit,
  categoryLabelZh: '服装',
  categoryLabelEn: 'Outfit',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/summer-thumb.webp',
  imageUrl: 'https://images.example.com/summer.webp',
  sourceUrl: 'https://example.com/summer',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: false,
  gender: CatalogGender.female,
  tags: ['夏季', 'Summer'],
);

const _springMaleOutfit = CatalogAsset(
  id: 'male-spring-outfit',
  titleZh: '男装春季夹克',
  titleEn: 'Menswear spring jacket',
  category: GalleryCategory.outfit,
  categoryLabelZh: '男装 · 春',
  categoryLabelEn: 'Menswear · Spring',
  promptZh: '海军蓝夹克',
  promptEn: 'Navy jacket',
  thumbnailUrl: 'https://images.example.com/male-thumb.webp',
  imageUrl: 'https://images.example.com/male.webp',
  sourceUrl: 'https://example.com/male',
  author: 'Test author',
  license: 'CC BY-ND 4.0',
  attribution: '',
  isAdult: false,
  gender: CatalogGender.male,
  tags: ['男装', '春', 'Spring'],
);

const _untaggedOutfit = CatalogAsset(
  id: 'untagged-outfit',
  titleZh: '针织外套裙装',
  titleEn: 'Knit outerwear dress',
  category: GalleryCategory.outfit,
  categoryLabelZh: '服装',
  categoryLabelEn: 'Outfit',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/untagged-thumb.webp',
  imageUrl: 'https://images.example.com/untagged.webp',
  sourceUrl: 'https://example.com/untagged',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: false,
  gender: CatalogGender.female,
);

const _standingPose = CatalogAsset(
  id: 'standing-pose',
  titleZh: '自然站姿',
  titleEn: 'Natural standing pose',
  category: GalleryCategory.pose,
  categoryLabelZh: '姿势',
  categoryLabelEn: 'Pose',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/standing-thumb.webp',
  imageUrl: 'https://images.example.com/standing.webp',
  sourceUrl: 'https://example.com/standing',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: false,
  poseNumber: 'P001',
  poseLine: '全身·标准',
  poseCategory: '站姿',
  poseMediaByRender: {
    CatalogPoseRenderMode.model: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/standing-thumb.webp',
      imageUrl: 'https://images.example.com/standing.webp',
      angles: [
        CatalogAngle(
          titleZh: '正面',
          titleEn: 'Front',
          thumbnailUrl: 'https://images.example.com/standing-thumb.webp',
          imageUrl: 'https://images.example.com/standing.webp',
        ),
      ],
    ),
    CatalogPoseRenderMode.depth: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/standing-depth-thumb.webp',
      imageUrl: 'https://images.example.com/standing-depth.webp',
      angles: [
        CatalogAngle(
          titleZh: '正面',
          titleEn: 'Front',
          thumbnailUrl: 'https://images.example.com/standing-depth-thumb.webp',
          imageUrl: 'https://images.example.com/standing-depth.webp',
        ),
      ],
    ),
  },
  tags: ['全身·标准', '站姿'],
);

const _sittingDeepPose = CatalogAsset(
  id: 'sitting-deep-pose',
  titleZh: '坐姿深度图',
  titleEn: 'Seated depth pose',
  category: GalleryCategory.pose,
  categoryLabelZh: '姿势',
  categoryLabelEn: 'Pose',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/sitting-thumb.webp',
  imageUrl: 'https://images.example.com/sitting.webp',
  sourceUrl: 'https://example.com/sitting',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: false,
  poseNumber: 'P002',
  poseLine: '全身·标准',
  poseCategory: '坐姿',
  poseMediaByRender: {
    CatalogPoseRenderMode.model: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/sitting-front-thumb.webp',
      imageUrl: 'https://images.example.com/sitting-front.webp',
      angles: [
        CatalogAngle(
          titleZh: '俯拍',
          titleEn: 'High angle',
          thumbnailUrl: 'https://images.example.com/sitting-front-thumb.webp',
          imageUrl: 'https://images.example.com/sitting-front.webp',
        ),
      ],
    ),
    CatalogPoseRenderMode.depth: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/sitting-depth-thumb.webp',
      imageUrl: 'https://images.example.com/sitting-depth.webp',
      angles: [
        CatalogAngle(
          titleZh: '俯拍',
          titleEn: 'High angle',
          thumbnailUrl: 'https://images.example.com/sitting-depth-thumb.webp',
          imageUrl: 'https://images.example.com/sitting-depth.webp',
        ),
      ],
    ),
  },
  tags: ['全身·标准', '坐姿'],
);

const _duoPose = CatalogAsset(
  id: 'duo-pose',
  titleZh: '双人互动',
  titleEn: 'Duo pose',
  category: GalleryCategory.pose,
  categoryLabelZh: '姿势',
  categoryLabelEn: 'Pose',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/duo-thumb.webp',
  imageUrl: 'https://images.example.com/duo.webp',
  sourceUrl: 'https://example.com/duo',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: true,
  poseNumber: 'P003',
  poseLine: '双人互动',
  poseCategory: '贴脸',
  poseMediaByRender: {
    CatalogPoseRenderMode.model: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/duo-thumb.webp',
      imageUrl: 'https://images.example.com/duo.webp',
      angles: [
        CatalogAngle(
          titleZh: '正面',
          titleEn: 'Front',
          thumbnailUrl: 'https://images.example.com/duo-thumb.webp',
          imageUrl: 'https://images.example.com/duo.webp',
        ),
      ],
    ),
    CatalogPoseRenderMode.depth: CatalogPoseMedia(
      thumbnailUrl: 'https://images.example.com/duo-depth-thumb.webp',
      imageUrl: 'https://images.example.com/duo-depth.webp',
      angles: [
        CatalogAngle(
          titleZh: '正面',
          titleEn: 'Front',
          thumbnailUrl: 'https://images.example.com/duo-depth-thumb.webp',
          imageUrl: 'https://images.example.com/duo-depth.webp',
        ),
      ],
    ),
  },
  tags: ['双人互动', '贴脸', '18+'],
);

final _testPng = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAIAAAAlC+aJAAAAYklEQVR4nO3PMQ0AIADAMA5k4gTxIIKjIVkVbHPtM342dcCrBrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQGtAa0BrQLSJAC1xcwEIEAAAAASUVORK5CYII=',
  ),
);

const _configuredButNotReady = ProviderProfile(
  id: 'provider-profile',
  providerId: 'test-provider',
  name: 'Test provider',
  baseUrl: 'https://images.example.com/v1',
  protocol: 'openai-compatible',
  model: 'test-image-model',
  hasApiKey: false,
  supportsImageGeneration: true,
);

const _readyProvider = ProviderProfile(
  id: 'ready-provider-profile',
  providerId: 'test-provider',
  name: 'Test provider',
  baseUrl: 'https://images.example.com/v1',
  protocol: 'openai-compatible',
  model: 'test-image-model',
  hasApiKey: true,
  supportsImageGeneration: true,
);

const _routingProvider = ProviderProfile(
  id: 'routing-provider-profile',
  providerId: 'openai-images',
  name: 'Routing provider',
  baseUrl: 'https://images.example.com/v1',
  protocol: 'OpenAI Images API',
  model: 'image-model',
  hasApiKey: true,
  supportsImageGeneration: true,
  enabledModels: [
    ProviderModelConfig(
      id: 'image-model',
      name: 'Image model',
      capabilities: {ProviderModelCapability.image},
    ),
    ProviderModelConfig(
      id: 'vision-text-model',
      name: 'Vision text model',
      capabilities: {ProviderModelCapability.text},
      inputCapabilities: {ProviderModelInputCapability.image},
    ),
  ],
);

class _GalleryHarness {
  _GalleryHarness({this.profiles = const [], this.catalogAssets = const []});

  final List<ProviderProfile> profiles;
  final List<CatalogAsset> catalogAssets;
  late GalleryController galleryController;

  void register() {
    Get.testMode = true;
    galleryController = GalleryController(
      catalogRepository: _CatalogRepository(catalogAssets),
      providerRepository: _ProviderRepository(profiles),
      generationGateway: _GenerationGateway(),
      logger: Logger(level: Level.off),
    );
    Get.put<GalleryController>(galleryController);
  }

  Widget app({Widget? home}) => GetMaterialApp(
    debugShowCheckedModeBanner: false,
    translations: AppTranslations(),
    locale: const Locale('zh', 'CN'),
    fallbackLocale: const Locale('zh', 'CN'),
    theme: TThemeBuilder.light(TThemeData.defaultData()),
    home: home ?? const GalleryPage(),
    onGenerateRoute: (settings) {
      if (settings.name != AppRoutes.gallerySearch) return null;
      return GetPageRoute<void>(
        settings: settings,
        page: () => const GallerySearchPage(),
        transition: Transition.fadeIn,
      );
    },
  );
}

class _CatalogRepository implements CatalogRepository {
  _CatalogRepository(this.assets);

  final List<CatalogAsset> assets;

  @override
  Future<List<CatalogAsset>> fetchAssets() async => assets;

  @override
  Future<Uint8List> fetchImage(String url) async => _testPng;
}

class _ProviderRepository implements ProviderRepository {
  _ProviderRepository(this.profiles);

  final List<ProviderProfile> profiles;

  @override
  Future<List<ProviderProfile>> loadProfiles() async => profiles;

  @override
  Future<ProviderAddResult> addProfile(ProviderProfile profile) async =>
      ProviderAddResult(profile: profile, wasAdded: true);

  @override
  Future<ProviderProfile> saveProfile(
    ProviderProfile profile, {
    required String apiKey,
  }) async => profile;

  @override
  Future<void> deleteProfile(ProviderProfile profile) async {}

  @override
  Future<String?> readApiKey(ProviderProfile profile) async => null;

  @override
  Future<ProviderProfile> createCustomProfile({
    required String baseUrl,
  }) async => _configuredButNotReady;
}

class _GenerationGateway implements GenerationGateway {
  @override
  int maximumReferenceImagesFor(ProviderProfile profile) => 0;

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async => GenerationResult(_testPng);
}

class _ControlledGenerationGateway implements GenerationGateway {
  int calls = 0;
  final prompts = <String>[];
  final _pending = <Completer<GenerationResult>>[];

  @override
  int maximumReferenceImagesFor(ProviderProfile profile) => 0;

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) {
    calls++;
    prompts.add(prompt);
    final pending = Completer<GenerationResult>();
    _pending.add(pending);
    return pending.future;
  }

  void completeNext() {
    _pending.removeAt(0).complete(GenerationResult(_testPng));
  }
}

class _FakeBackgroundRemovalService implements BackgroundRemovalService {
  int calls = 0;

  @override
  Future<Uint8List> removeBackground(
    Uint8List imageBytes, {
    String mimeType = 'image/png',
  }) async {
    calls++;
    return _cutoutPng;
  }
}

class _PromptAwareGateway implements PromptAwareGenerationGateway {
  _PromptAwareGateway({this.maximumReferences = 3});

  static const optimizedPrompt =
      'An optimized fashion editorial prompt preserving all references.';

  final int maximumReferences;
  int optimizationCalls = 0;
  int generationCalls = 0;
  int lastOptimizationPhotoCount = -1;
  final optimizedPrompts = <String>[];
  final generationPrompts = <String>[];

  @override
  int maximumReferenceImagesFor(ProviderProfile profile) => maximumReferences;

  @override
  Future<String> optimizePrompt({
    required ProviderProfile textProfile,
    required String basePrompt,
    required List<SelectedPhoto> photos,
    required List<String> photoRoles,
  }) async {
    optimizationCalls++;
    optimizedPrompts.add(basePrompt);
    lastOptimizationPhotoCount = photos.length;
    return optimizedPrompt;
  }

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async {
    generationCalls++;
    generationPrompts.add(prompt);
    return GenerationResult(_testPng);
  }
}

Future<void> _waitFor(bool Function() condition) async {
  for (var attempt = 0; attempt < 20; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(Duration.zero);
  }
  fail('condition was not reached');
}

final _cutoutPng = Uint8List.fromList(const [137, 80, 78, 71, 13, 10, 26, 10]);
