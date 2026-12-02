import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/core/app/routes/app_routes.dart';
import 'package:posewear/core/design_system/posewear_icons.dart';
import 'package:posewear/core/design_system/posewear_search_field.dart';
import 'package:posewear/features/gallery/controllers/gallery_controller.dart';
import 'package:posewear/features/gallery/domain/catalog_asset.dart';
import 'package:posewear/features/gallery/domain/catalog_repository.dart';
import 'package:posewear/features/home/controllers/home_controller.dart';
import 'package:posewear/features/settings/controllers/provider_settings_controller.dart';
import 'package:posewear/features/settings/domain/model_selection.dart';
import 'package:posewear/features/settings/domain/provider_model.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';
import 'package:posewear/features/settings/domain/provider_repository.dart';
import 'package:posewear/features/studio/controllers/studio_controller.dart';
import 'package:posewear/features/studio/domain/background_removal_service.dart';
import 'package:posewear/features/studio/domain/generation_gateway.dart';
import 'package:posewear/features/studio/domain/generation_types.dart';
import 'package:posewear/features/studio/domain/photo_repository.dart';
import 'package:posewear/features/studio/domain/prompt_optimization_gateway.dart';
import 'package:posewear/features/studio/domain/result_export_repository.dart';
import 'package:posewear/features/studio/domain/studio_preferences_repository.dart';
import 'package:posewear/features/studio/presentation/studio_page.dart';
import 'package:posewear/features/studio/presentation/try_on_result_page.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Harness harness;

  setUp(() {
    Get.testMode = true;
    harness = _Harness();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('shows one try-on step and fits compact and large phones', (
    tester,
  ) async {
    await harness.register();

    for (final size in [const Size(360, 780), const Size(430, 932)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('AI 试穿'), findsOneWidget);
      expect(find.bySemanticsLabel('返回'), findsOneWidget);
      expect(
        tester.getCenter(find.text('AI 试穿')).dx,
        closeTo(size.width / 2, 1),
      );
      expect(find.text('选择试穿人物'), findsOneWidget);
      expect(find.text('服装（试穿服饰）'), findsNothing);
      expect(find.text('生成描述'), findsNothing);
      expect(find.text('从相册上传人物照片'), findsOneWidget);
      expect(find.text('从人像库选择'), findsOneWidget);
      expect(find.text('下一步'), findsOneWidget);
      expect(find.text('人物照片为必选项'), findsOneWidget);
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('uses a neutral placeholder in the first three empty steps', (
    tester,
  ) async {
    await harness.register();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    const stepTitles = ['选择试穿人物', '选择试穿服装', '选择目标姿势'];
    for (var index = 0; index < stepTitles.length; index++) {
      expect(find.text(stepTitles[index]), findsOneWidget);
      expect(find.bySemanticsLabel('尚未选择照片'), findsOneWidget);
      expect(find.text('示例预览 · 不参与生成'), findsNothing);

      if (index == 0) {
        harness.studio.attachCatalogPhoto(
          PhotoRole.person,
          SelectedPhoto(bytes: _testPng),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('下一步'));
      } else {
        await tester.tap(find.text('跳过'));
      }
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets(
    'catalog picker reuses search UI without keyboard layout errors',
    (tester) async {
      await harness.register();
      final gallery = GalleryController(
        catalogRepository: _FakeCatalogRepository(),
        providerRepository: _FakeProviderRepository(const []),
        generationGateway: harness.gateway,
        logger: harness.logger,
      );
      Get.put<GalleryController>(gallery);
      await gallery.ensureCatalogLoaded();
      await tester.binding.setSurfaceSize(const Size(360, 780));
      await tester.pumpWidget(harness.app());
      await tester.pumpAndSettle();

      await tester.tap(find.text('从人像库选择'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.byType(PoseWearSearchField), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'portrait');
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const ValueKey('posewear-search-field-shell')),
        findsOne,
      );
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets('moves through the wizard to the summary and model selector', (
    tester,
  ) async {
    harness = _Harness.withReadyProvider();
    await harness.register();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    harness.studio.attachCatalogPhoto(
      PhotoRole.person,
      SelectedPhoto(bytes: _testPng),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('选择试穿服装'), findsOneWidget);
    await tester.tap(find.text('跳过'));
    await tester.pumpAndSettle();
    expect(find.text('选择目标姿势'), findsOneWidget);
    await tester.tap(find.text('跳过'));
    await tester.pumpAndSettle();
    expect(find.text('补充生成描述'), findsOneWidget);
    await tester.tap(find.text('查看试穿'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('确认试穿'), findsOneWidget);
    expect(find.text('已选素材'), findsOneWidget);
    expect(find.text('生成模型'), findsOneWidget);
    expect(find.textContaining('Test Image Provider'), findsOneWidget);
    expect(find.bySemanticsLabel('重新开始选择'), findsOneWidget);
    expect(find.text('开始生成'), findsOneWidget);
    expect(tester.getTopLeft(find.text('已选素材')).dy, lessThan(100));
    final restartIcon = tester.widget<PoseWearGlyph>(
      find.descendant(
        of: find.byKey(const ValueKey('studio-restart-button')),
        matching: find.byType(PoseWearGlyph),
      ),
    );
    expect(restartIcon.size, 28);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('explains a configured text-only model in the model picker', (
    tester,
  ) async {
    harness = _Harness(profiles: [_Harness._opencodeGoTextProvider]);
    await harness.register();
    harness.studio.goToStep(StudioController.summaryStep);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(harness.app());
    await tester.pumpAndSettle();

    expect(find.text('当前配置只支持文本或图像理解，需要添加支持图像输出的模型后才能试穿。'), findsOneWidget);
    final modelPicker = find.text('选择模型');
    await tester.ensureVisible(modelPicker);
    await tester.tap(modelPicker);
    await tester.pumpAndSettle();

    expect(find.text('选择生成模型'), findsOneWidget);
    expect(find.text('OpenCode Go'), findsNothing);
    expect(find.text('文本'), findsNothing);
    expect(find.text('添加支持生图的服务商'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  test('restores and persists the last selected generation model', () async {
    harness = _Harness(
      profiles: [_Harness._defaultProvider, _Harness._secondProvider],
      lastModelId: _Harness._secondProvider.id,
    );
    await harness.register();
    await harness.studio.restoreLastSelectedModel();

    expect(
      harness.studio.selectedModel.value?.profileId,
      _Harness._secondProvider.id,
    );
    await harness.studio.selectProvider(_Harness._defaultProvider.id);
    expect(harness.preferences.lastModelId, _Harness._defaultProvider.id);
  });

  test('blocks generation until a ready model is selected', () async {
    await harness.register();
    final error = await harness.studio.generate();

    expect(error, 'studio_error_profile');
    expect(harness.gateway.calls, 0);
  });

  test('requires a person photo even when a provider is ready', () async {
    harness = _Harness.withReadyProvider();
    await harness.register();
    await harness.studio.selectProvider(harness.provider.id);

    final error = await harness.studio.generate();

    expect(error, 'studio_error_person_required');
    expect(harness.gateway.calls, 0);
  });

  test(
    'optimizes a try-on prompt with the default vision text model',
    () async {
      harness = _Harness.withPromptOptimization();
      await harness.register();
      await harness.providerSettings.setPromptOptimizationEnabled(true);
      harness.studio.attachCatalogPhoto(
        PhotoRole.person,
        SelectedPhoto(bytes: _testPng),
      );

      final error = await harness.studio.generate();

      expect(error, isNull);
      expect(harness.gateway.optimizationCalls, 1);
      expect(harness.gateway.calls, 1);
      expect(harness.gateway.lastPrompt, _FakeGateway.optimizedPrompt);
    },
  );

  testWidgets(
    'shows estimated image progress and keeps generation disabled in flight',
    (tester) async {
      harness = _Harness.withReadyProvider();
      await harness.register();
      harness.studio.attachCatalogPhoto(
        PhotoRole.person,
        SelectedPhoto(bytes: _testPng),
      );
      harness.studio.goToStep(StudioController.summaryStep);
      final pending = Completer<GenerationResult>();
      harness.gateway.pending = pending;
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(harness.app());
      await tester.pump();

      final generation = harness.studio.generate();
      await tester.pump();
      await tester.pump();

      expect(harness.studio.isGenerating.value, isTrue);
      expect(harness.studio.generationProgress.value, greaterThan(0));
      expect(
        find.byKey(const ValueKey('studio-generation-placeholder')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('image-generation-placeholder-grid')),
        findsOneWidget,
      );
      expect(find.text('正在生成…'), findsOneWidget);
      expect(
        tester
            .widget<TButton>(
              find.byKey(const ValueKey('studio-generating-button')),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);

      pending.complete(GenerationResult(_testPng));
      await tester.pump();
      expect(await generation, isNull);
      await tester.pump();

      expect(harness.studio.generationProgress.value, 1);
      expect(harness.studio.isGenerating.value, isFalse);
      expect(
        find.byKey(const ValueKey('studio-generation-placeholder')),
        findsNothing,
      );
    },
  );

  test(
    'uses selected photos and a fallback prompt for an empty description',
    () async {
      harness = _Harness.withReadyProvider();
      await harness.register();
      await harness.studio.selectProvider(harness.provider.id);
      await harness.studio.choosePhoto(PhotoRole.person);
      await harness.studio.choosePhoto(PhotoRole.outfit);
      await harness.studio.choosePhoto(PhotoRole.pose);

      final error = await harness.studio.generate();

      expect(error, isNull);
      expect(harness.gateway.calls, 1);
      expect(harness.gateway.lastPhotos, hasLength(3));
      expect(harness.gateway.lastPrompt, isNotEmpty);
      expect(
        harness.gateway.lastPrompt,
        contains('Image 1 is the person reference'),
      );
      expect(
        harness.gateway.lastPrompt,
        contains('Preserve the exact facial identity'),
      );
      expect(
        harness.gateway.lastPrompt,
        contains('Image 2 is the outfit reference'),
      );
      expect(harness.gateway.lastPrompt, contains('Preserve its silhouette'));
      expect(
        harness.gateway.lastPrompt,
        contains('Image 3 is the pose reference'),
      );
      expect(
        harness.gateway.lastPrompt,
        contains('Match its body orientation'),
      );
      expect(
        harness.gateway.lastPrompt,
        contains('fully transparent background with a real alpha channel'),
      );
      expect(harness.studio.result.value, isNotNull);
      expect(harness.resultExports.savedImages, isEmpty);
    },
  );

  test('preserves an explicitly requested try-on background', () async {
    harness = _Harness.withReadyProvider();
    await harness.register();
    await harness.studio.selectProvider(harness.provider.id);
    await harness.studio.choosePhoto(PhotoRole.person);
    harness.studio.usePrompt('背景改为夜晚城市街头');

    final error = await harness.studio.generate();

    expect(error, isNull);
    expect(harness.gateway.lastPrompt, contains('背景改为夜晚城市街头'));
    expect(
      harness.gateway.lastPrompt,
      contains('if the user prompt above explicitly requests another'),
    );
    expect(
      harness.gateway.lastPrompt,
      contains('Otherwise, output a fully transparent background'),
    );
  });

  test('removes a default try-on background on the device', () async {
    final service = _FakeBackgroundRemovalService();
    harness = _Harness(
      profiles: const [_Harness._defaultProvider],
      backgroundRemovalService: service,
    );
    await harness.register();
    await harness.studio.choosePhoto(PhotoRole.person);

    final error = await harness.studio.generate();

    expect(error, isNull);
    expect(service.calls, 1);
    expect(harness.studio.result.value?.mimeType, 'image/png');
    expect(harness.studio.result.value?.bytes, orderedEquals(_cutoutPng));
  });

  test('does not replace an explicitly requested background', () async {
    final service = _FakeBackgroundRemovalService();
    harness = _Harness(
      profiles: const [_Harness._defaultProvider],
      backgroundRemovalService: service,
    );
    await harness.register();
    await harness.studio.choosePhoto(PhotoRole.person);
    harness.studio.usePrompt('背景改为夜晚城市街头');

    final error = await harness.studio.generate();

    expect(error, isNull);
    expect(service.calls, 0);
    expect(harness.studio.result.value?.bytes, orderedEquals(_testPng));
  });

  test('keeps the generated result when local cutout fails', () async {
    harness = _Harness(
      profiles: const [_Harness._defaultProvider],
      backgroundRemovalService: _FailingBackgroundRemovalService(),
    );
    await harness.register();
    await harness.studio.choosePhoto(PhotoRole.person);

    final error = await harness.studio.generate();

    expect(error, isNull);
    expect(harness.studio.result.value?.bytes, orderedEquals(_testPng));
  });

  test(
    'saves to the system gallery only after explicit confirmation',
    () async {
      harness = _Harness.withReadyProvider();
      await harness.register();
      await harness.studio.selectProvider(harness.provider.id);
      await harness.studio.choosePhoto(PhotoRole.person);

      expect(await harness.studio.generate(), isNull);
      final generated = harness.studio.result.value!;
      expect(harness.resultExports.savedImages, isEmpty);

      await harness.studio.saveResult(generated);

      expect(harness.resultExports.savedImages, [generated]);
    },
  );

  testWidgets('shows one final image with sharing and save format actions', (
    tester,
  ) async {
    await harness.register();
    harness.studio.result.value = GenerationResult(_testPng);
    harness.studio.personPhoto.value = SelectedPhoto(bytes: _testPng);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      harness.app(
        home: TryOnResultPage(posterCapture: (_, _) async => Uint8List(256)),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('试穿结果'), findsOneWidget);
    expect(find.text('分享'), findsOneWidget);
    expect(find.text('保存'), findsOneWidget);
    expect(find.byKey(const ValueKey('try-on-final-image')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('try-on-result-image-frame')),
        matching: find.byType(ColoredBox),
      ),
      findsNothing,
    );
    expect(find.text('原图'), findsNothing);
    expect(find.text('试穿效果'), findsNothing);
    final shareButton = tester.widget<TButton>(
      find.byKey(const ValueKey('result-share-button')),
    );
    final saveButton = tester.widget<TButton>(
      find.byKey(const ValueKey('result-save-button')),
    );
    expect(shareButton.variant, TButtonVariant.fill);
    expect(shareButton.colorPreset, TButtonColorPreset.defaultTheme);
    expect(saveButton.variant, TButtonVariant.ghost);
    expect(saveButton.colorPreset, TButtonColorPreset.primary);

    await tester.tap(find.byKey(const ValueKey('try-on-final-image')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    var viewerPage = find.byKey(const ValueKey('posewear-image-viewer'));
    expect(viewerPage, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('posewear-image-viewer')), findsNothing);

    await tester.tap(find.text('分享'));
    await tester.pumpAndSettle();
    expect(find.text('分享方式'), findsOneWidget);
    expect(find.text('分享成图'), findsOneWidget);
    expect(find.text('分享穿搭海报'), findsOneWidget);
    expect(find.text('确认分享'), findsOneWidget);
    expect(harness.resultExports.sharedImages, isEmpty);
    await tester.tap(find.text('确认分享'));
    await tester.pumpAndSettle();
    expect(harness.resultExports.sharedImages, [harness.studio.result.value]);

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('导出方式'), findsOneWidget);
    expect(find.text('仅保存到系统相册，不建立应用内历史'), findsOneWidget);
    expect(find.text('成图'), findsOneWidget);
    expect(find.text('穿搭海报'), findsOneWidget);
    expect(find.text('确认保存'), findsOneWidget);

    final savePreview = find.byKey(const ValueKey('save-format-image-preview'));
    expect(savePreview.hitTestable(), findsOneWidget);
    await tester.tap(savePreview);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    viewerPage = find.byKey(const ValueKey('posewear-image-viewer'));
    expect(viewerPage, findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('posewear-image-viewer')), findsNothing);
    expect(find.text('导出方式'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('returns from the result directly to the route before studio', (
    tester,
  ) async {
    harness = _Harness.withReadyProvider();
    await harness.register();
    harness.studio.attachCatalogPhoto(
      PhotoRole.person,
      SelectedPhoto(bytes: _testPng),
    );
    harness.studio.goToStep(StudioController.summaryStep);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('zh', 'CN'),
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: Scaffold(
          body: Center(
            child: TButton(
              onPressed: () => Get.toNamed<void>(AppRoutes.studio),
              child: const Text('打开试穿'),
            ),
          ),
        ),
        getPages: [
          GetPage(name: AppRoutes.studio, page: () => const StudioPage()),
          GetPage(
            name: AppRoutes.studioResult,
            page: () =>
                TryOnResultPage(posterCapture: (_, _) async => Uint8List(256)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('打开试穿'));
    await tester.pumpAndSettle();
    expect(find.text('确认试穿'), findsOneWidget);

    await tester.tap(find.text('开始生成'));
    await tester.pumpAndSettle();
    expect(find.text('试穿结果'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('打开试穿'), findsOneWidget);
    expect(find.text('确认试穿'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('shares the composed poster when selected', (tester) async {
    await harness.register();
    harness.studio.result.value = GenerationResult(_testPng);
    harness.studio.personPhoto.value = SelectedPhoto(bytes: _testPng);
    harness.studio.outfitPhoto.value = SelectedPhoto(bytes: _testPng);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      harness.app(
        home: TryOnResultPage(posterCapture: (_, _) async => Uint8List(256)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('分享'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('分享穿搭海报'));
    await tester.pump();
    await tester.tap(find.text('确认分享'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(harness.resultExports.sharedImages, hasLength(1));
    expect(
      harness.resultExports.sharedImages.single.bytes.length,
      greaterThan(100),
    );
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('saves the selected poster composition after confirmation', (
    tester,
  ) async {
    await harness.register();
    harness.studio.result.value = GenerationResult(_testPng);
    harness.studio.personPhoto.value = SelectedPhoto(bytes: _testPng);
    harness.studio.outfitPhoto.value = SelectedPhoto(bytes: _testPng);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      harness.app(
        home: TryOnResultPage(posterCapture: (_, _) async => Uint8List(256)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('穿搭海报'));
    await tester.pump();
    await tester.tap(find.text('确认保存'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(harness.resultExports.savedImages, hasLength(1));
    expect(harness.resultExports.savedImages.single.mimeType, 'image/png');
    expect(
      harness.resultExports.savedImages.single.bytes.length,
      greaterThan(100),
    );
    await tester.binding.setSurfaceSize(null);
  });
}

final _testPng = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jluQAAAAASUVORK5CYII=',
  ),
);

final _cutoutPng = Uint8List.fromList(const [137, 80, 78, 71, 13, 10, 26, 10]);

class _Harness {
  _Harness({
    List<ProviderProfile> profiles = const [],
    String? lastModelId,
    this.backgroundRemovalService,
  }) : profiles = profiles,
       provider = profiles.isEmpty ? _defaultProvider : profiles.first,
       preferences = _FakeStudioPreferencesRepository(
         _restoredSelection(profiles, lastModelId),
       ),
       logger = Logger(level: Level.off);

  factory _Harness.withReadyProvider() =>
      _Harness(profiles: [_defaultProvider]);

  factory _Harness.withPromptOptimization() =>
      _Harness(profiles: [_promptOptimizationProvider]);

  final List<ProviderProfile> profiles;
  final ProviderProfile provider;
  final _FakeStudioPreferencesRepository preferences;
  final Logger logger;
  final _FakeGateway gateway = _FakeGateway();
  final _FakePhotoRepository photos = _FakePhotoRepository();
  final _FakeResultExportRepository resultExports =
      _FakeResultExportRepository();
  final BackgroundRemovalService? backgroundRemovalService;
  late ProviderSettingsController providerSettings;
  late StudioController studio;

  Future<void> register() async {
    providerSettings = ProviderSettingsController(
      _FakeProviderRepository(profiles),
      logger,
    );
    Get.put<ProviderSettingsController>(providerSettings);
    await providerSettings.ensureLoaded();
    if (profiles.isNotEmpty) providerSettings.profiles.assignAll(profiles);
    Get.put<HomeController>(HomeController());
    studio = StudioController(
      generationGateway: gateway,
      photoRepository: photos,
      resultExportRepository: resultExports,
      preferencesRepository: preferences,
      providerSettings: providerSettings,
      promptOptimizationGateway: gateway,
      backgroundRemovalService: backgroundRemovalService,
      logger: logger,
    );
    Get.put<StudioController>(studio);
    await studio.restoreLastSelectedModel();
  }

  Widget app({Widget? home}) => GetMaterialApp(
    debugShowCheckedModeBanner: false,
    translations: AppTranslations(),
    locale: const Locale('zh', 'CN'),
    fallbackLocale: const Locale('zh', 'CN'),
    theme: TThemeBuilder.light(TThemeData.defaultData()),
    home: home ?? const StudioPage(),
  );

  static const _defaultProvider = ProviderProfile(
    id: 'test-provider-profile',
    providerId: 'test-provider',
    name: 'Test Image Provider',
    baseUrl: 'https://images.example.com/v1',
    protocol: 'openai-compatible',
    model: 'test-image-model',
    hasApiKey: true,
    supportsImageGeneration: true,
  );

  static const _secondProvider = ProviderProfile(
    id: 'second-test-profile',
    providerId: 'google-gemini',
    name: 'Google Gemini',
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
    protocol: 'Gemini Images API',
    model: 'gemini-test-image',
    hasApiKey: true,
    supportsImageGeneration: true,
  );

  static const _opencodeGoTextProvider = ProviderProfile(
    id: 'opencode-go-text-profile',
    providerId: 'opencode-go',
    name: 'OpenCode Go',
    baseUrl: 'https://opencode.ai/inference/go',
    protocol: 'Gateway API; image support not verified',
    model: 'deepseek-v4.1-flash',
    hasApiKey: true,
    supportsImageGeneration: false,
  );

  static const _promptOptimizationProvider = ProviderProfile(
    id: 'prompt-routing-profile',
    providerId: 'openai-images',
    name: 'Prompt Routing Provider',
    baseUrl: 'https://api.example.com/v1',
    protocol: 'OpenAI Images API',
    model: 'image-model',
    hasApiKey: true,
    supportsImageGeneration: true,
    enabledModels: [
      ProviderModelConfig(
        id: 'image-model',
        name: 'Image Model',
        capabilities: {ProviderModelCapability.image},
      ),
      ProviderModelConfig(
        id: 'vision-text-model',
        name: 'Vision Text Model',
        capabilities: {ProviderModelCapability.text},
        inputCapabilities: {ProviderModelInputCapability.image},
      ),
    ],
  );

  static ModelSelection? _restoredSelection(
    List<ProviderProfile> profiles,
    String? profileId,
  ) {
    if (profileId == null) return null;
    for (final profile in profiles) {
      if (profile.id != profileId) continue;
      final models = profile.effectiveEnabledModels;
      if (models.isEmpty) return null;
      return ModelSelection(profileId: profile.id, modelId: models.first.id);
    }
    return null;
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

class _FailingBackgroundRemovalService implements BackgroundRemovalService {
  @override
  Future<Uint8List> removeBackground(
    Uint8List imageBytes, {
    String mimeType = 'image/png',
  }) {
    throw StateError('cutout unavailable');
  }
}

class _FakeGateway implements GenerationGateway, PromptOptimizationGateway {
  static const optimizedPrompt =
      'A concise optimized fashion try-on prompt with every reference preserved.';

  int calls = 0;
  int optimizationCalls = 0;
  String? lastPrompt;
  List<SelectedPhoto> lastPhotos = const [];
  Completer<GenerationResult>? pending;

  @override
  int maximumReferenceImagesFor(ProviderProfile profile) => 3;

  @override
  Future<String> optimizePrompt({
    required ProviderProfile textProfile,
    required String basePrompt,
    required List<SelectedPhoto> photos,
    required List<String> photoRoles,
  }) async {
    optimizationCalls++;
    return optimizedPrompt;
  }

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async {
    calls++;
    lastPrompt = prompt;
    lastPhotos = photos;
    final pending = this.pending;
    if (pending != null) return pending.future;
    return GenerationResult(_testPng);
  }
}

class _FakePhotoRepository implements PhotoRepository {
  int calls = 0;

  @override
  Future<SelectedPhoto?> choosePhoto() async {
    calls++;
    return SelectedPhoto(bytes: _testPng);
  }
}

class _FakeResultExportRepository implements ResultExportRepository {
  final savedImages = <GenerationResult>[];
  final sharedImages = <GenerationResult>[];

  @override
  Future<void> saveToGallery(GenerationResult image) async {
    savedImages.add(image);
  }

  @override
  Future<bool> shareImage(GenerationResult image) async {
    sharedImages.add(image);
    return true;
  }
}

class _FakeProviderRepository implements ProviderRepository {
  _FakeProviderRepository(this.profiles);

  final List<ProviderProfile> profiles;

  @override
  Future<ProviderAddResult> addProfile(ProviderProfile profile) async =>
      ProviderAddResult(profile: profile, wasAdded: true);

  @override
  Future<ProviderProfile> createCustomProfile({
    required String baseUrl,
  }) async => profiles.isEmpty ? _Harness._defaultProvider : profiles.first;

  @override
  Future<void> deleteProfile(ProviderProfile profile) async {}

  @override
  Future<List<ProviderProfile>> loadProfiles() async => profiles;

  @override
  Future<String?> readApiKey(ProviderProfile profile) async => null;

  @override
  Future<ProviderProfile> saveProfile(
    ProviderProfile profile, {
    required String apiKey,
  }) async => profile;
}

class _FakeStudioPreferencesRepository implements StudioPreferencesRepository {
  _FakeStudioPreferencesRepository(this._lastSelection);

  ModelSelection? _lastSelection;

  String? get lastModelId => _lastSelection?.profileId;

  @override
  Future<ModelSelection?> readLastSelectedModel() async => _lastSelection;

  @override
  Future<void> saveLastSelectedModel(ModelSelection selection) async {
    _lastSelection = selection;
  }
}

class _FakeCatalogRepository implements CatalogRepository {
  @override
  Future<List<CatalogAsset>> fetchAssets() async => const [_portraitAsset];

  @override
  Future<Uint8List> fetchImage(String url) async => _testPng;
}

const _portraitAsset = CatalogAsset(
  id: 'portrait:test',
  titleZh: '测试人像',
  titleEn: 'Test portrait',
  category: GalleryCategory.portrait,
  categoryLabelZh: '人像',
  categoryLabelEn: 'Portrait',
  promptZh: '测试人像',
  promptEn: 'Test portrait',
  thumbnailUrl: 'https://images.example.com/portrait-thumb.webp',
  imageUrl: 'https://images.example.com/portrait.webp',
  sourceUrl: 'https://example.com',
  author: 'Test',
  license: 'Test',
  attribution: 'Test',
  isAdult: false,
);
