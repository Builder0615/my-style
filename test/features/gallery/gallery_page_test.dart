import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:photo_view/photo_view.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/features/gallery/controllers/gallery_controller.dart';
import 'package:posewear/features/gallery/domain/catalog_asset.dart';
import 'package:posewear/features/gallery/domain/catalog_repository.dart';
import 'package:posewear/features/gallery/domain/inspiration_repository.dart';
import 'package:posewear/features/gallery/domain/library_filter.dart';
import 'package:posewear/features/gallery/presentation/catalog_asset_card.dart';
import 'package:posewear/features/gallery/presentation/gallery_detail_page.dart';
import 'package:posewear/features/gallery/presentation/gallery_page.dart';
import 'package:posewear/features/gallery/presentation/material_library_page.dart';
import 'package:posewear/core/design_system/posewear_icons.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';
import 'package:posewear/features/settings/domain/provider_repository.dart';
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

  test('advances inspiration progress across three generated looks', () async {
    final gateway = _ControlledGenerationGateway();
    final controller = GalleryController(
      catalogRepository: _CatalogRepository(const [
        _springOutfit,
        _standingPose,
        _portraitAsset,
      ]),
      stateRepository: _CatalogStateRepository(),
      inspirationRepository: _InspirationRepository(false),
      providerRepository: _ProviderRepository(const [_readyProvider]),
      generationGateway: gateway,
      logger: Logger(level: Level.off),
    );
    await controller.ensureCatalogLoaded();

    final generation = controller.openInspiration();
    await _waitFor(() => gateway.calls == 1);
    expect(controller.inspirationProgress.value, lessThan(0.37));

    gateway.completeNext();
    await _waitFor(() => gateway.calls == 2);
    expect(controller.inspirationProgress.value, greaterThanOrEqualTo(0.37));
    expect(controller.inspirationProgress.value, lessThan(0.7));

    gateway.completeNext();
    await _waitFor(() => gateway.calls == 3);
    expect(controller.inspirationProgress.value, greaterThanOrEqualTo(0.655));
    expect(controller.inspirationProgress.value, lessThan(1));

    gateway.completeNext();
    await generation;

    expect(controller.inspirationResults, hasLength(3));
    expect(controller.inspirationProgress.value, 1);
    expect(controller.isInspirationLoading.value, isFalse);
  });

  testWidgets('shows cached daily inspiration before provider empty state', (
    tester,
  ) async {
    final harness = _GalleryHarness(
      profiles: [_configuredButNotReady],
      restoreDailyInspiration: true,
    );
    harness.register();
    await tester.pumpWidget(harness.app());
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }

    expect(find.text('AI 穿搭灵感'), findsOneWidget);
    expect(find.text('完整造型参考'), findsOneWidget);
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

  testWidgets('portrait library shows every portrait without fake facets', (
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

    expect(find.text('半身像'), findsNothing);
    expect(find.text('全身'), findsNothing);
    expect(find.text('共 2 项素材'), findsOneWidget);
    expect(find.text('人像参考'), findsOneWidget);
    expect(find.text('男性参考'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('library-filter-button-portrait')),
      findsOneWidget,
    );
    final portraitFilter = tester.widget<TButton>(
      find.byKey(const ValueKey('library-filter-button-portrait')),
    );
    expect(portraitFilter.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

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

  test('pose filters use manifest kind and exact category tags', () async {
    final harness = _GalleryHarness(
      catalogAssets: [_standingPose, _sittingDeepPose, _duoPose],
    );
    harness.register();
    await harness.galleryController.ensureCatalogLoaded();

    expect(
      harness.galleryController
          .filteredAssetsFor(GalleryCategory.pose)
          .map((asset) => asset.id),
      ['standing-pose', 'duo-pose'],
    );

    harness.galleryController.applyPoseFilter(
      source: PoseSourceFilter.standard,
      categories: const {PoseCategoryFilter.sitting},
    );
    expect(
      harness.galleryController.filteredAssetsFor(GalleryCategory.pose),
      isEmpty,
    );

    harness.galleryController.applyPoseFilter(
      source: PoseSourceFilter.deep,
      categories: const {},
    );
    expect(
      harness.galleryController
          .filteredAssetsFor(GalleryCategory.pose)
          .map((asset) => asset.id),
      ['sitting-deep-pose'],
    );
  });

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
      expect(find.text('姿势分类'), findsOneWidget);
      expect(find.text('性别'), findsNothing);
      expect(find.text('18+ 内容'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('filter-pose-sitting')));
      await tester.tap(find.byKey(const ValueKey('filter-pose-duo')));
      await tester.tap(find.byKey(const ValueKey('filter-adult-content')));
      await tester.tap(find.text('完成'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('筛选'), findsNothing);
      expect(harness.galleryController.selectedPoseCategories, {
        PoseCategoryFilter.sitting,
        PoseCategoryFilter.duo,
      });
      expect(harness.galleryController.showAdultContent.value, isTrue);
      expect(
        find.byKey(const ValueKey('library-filter-active-badge')),
        findsOneWidget,
      );
      expect(find.text('3'), findsOneWidget);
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
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('library-filter-button-outfit')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('性别'), findsOneWidget);
    expect(find.text('分类'), findsOneWidget);
    expect(find.text('姿势分类'), findsNothing);
    expect(find.text('18+ 内容'), findsOneWidget);

    await tester.tap(find.text('男装'));
    await tester.tap(find.text('春季'));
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

  testWidgets(
    'asset detail supports angle carousel, favorite artwork and fullscreen',
    (tester) async {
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
        findsOneWidget,
      );

      await tester.tap(find.text('侧面'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        harness.galleryController.selectedAngleIndexFor(_multiAnglePose),
        1,
      );
      expect(find.text('2/3'), findsOneWidget);

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is PoseWearGlyph &&
              widget.asset.path.endsWith('favorite_empty.webp'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is PoseWearGlyph &&
              widget.asset.path.endsWith('favorite_filled.webp'),
        ),
        findsOneWidget,
      );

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
              widget is PoseWearGlyph &&
              widget.asset.path.endsWith('close.webp'),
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
    },
  );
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
  tags: ['全身', '正面'],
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
  tags: ['站姿', '全身·标准'],
);

const _sittingDeepPose = CatalogAsset(
  id: 'sitting-deep-pose',
  titleZh: '坐姿深度图',
  titleEn: 'Seated depth pose',
  category: GalleryCategory.deepPose,
  categoryLabelZh: '深度姿势',
  categoryLabelEn: 'Depth pose',
  promptZh: '',
  promptEn: '',
  thumbnailUrl: 'https://images.example.com/sitting-thumb.webp',
  imageUrl: 'https://images.example.com/sitting.webp',
  sourceUrl: 'https://example.com/sitting',
  author: 'Test author',
  license: 'Test license',
  attribution: '',
  isAdult: false,
  tags: ['坐姿', '全身·标准'],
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
  isAdult: false,
  tags: ['站姿', '双人互动'],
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

class _GalleryHarness {
  _GalleryHarness({
    this.profiles = const [],
    this.restoreDailyInspiration = false,
    this.catalogAssets = const [],
  });

  final List<ProviderProfile> profiles;
  final bool restoreDailyInspiration;
  final List<CatalogAsset> catalogAssets;
  late GalleryController galleryController;

  void register() {
    Get.testMode = true;
    galleryController = GalleryController(
      catalogRepository: _CatalogRepository(catalogAssets),
      stateRepository: _CatalogStateRepository(),
      inspirationRepository: _InspirationRepository(restoreDailyInspiration),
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

class _CatalogStateRepository implements CatalogStateRepository {
  @override
  Future<Set<String>> loadFavorites() async => const {};

  @override
  Future<List<String>> loadRecentIds() async => const [];

  @override
  Future<void> saveFavorites(Set<String> ids) async {}

  @override
  Future<void> saveRecentIds(List<String> ids) async {}
}

class _InspirationRepository implements InspirationRepository {
  _InspirationRepository(this.restoreDailyInspiration);

  final bool restoreDailyInspiration;

  @override
  Future<DailyInspirationSnapshot?> loadForDay(DateTime day) async {
    if (!restoreDailyInspiration) return null;
    return DailyInspirationSnapshot(
      dayKey: 'cached-day',
      generatedAt: day,
      looks: [
        for (var i = 0; i < 3; i++)
          InspirationLook(path: 'look-$i', mimeType: 'image/png'),
      ],
    );
  }

  @override
  Future<Uint8List> readLook(InspirationLook look) async => _testPng;

  @override
  Future<void> saveForDay(
    DateTime day,
    List<InspirationLookContent> looks,
  ) async {}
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
    final pending = Completer<GenerationResult>();
    _pending.add(pending);
    return pending.future;
  }

  void completeNext() {
    _pending.removeAt(0).complete(GenerationResult(_testPng));
  }
}

Future<void> _waitFor(bool Function() condition) async {
  for (var attempt = 0; attempt < 20; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(Duration.zero);
  }
  fail('condition was not reached');
}
