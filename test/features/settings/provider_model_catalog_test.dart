import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/core/app/routes/app_routes.dart';
import 'package:posewear/data/providers/provider_catalog.dart';
import 'package:posewear/features/settings/data/dio_provider_model_catalog_repository.dart';
import 'package:posewear/features/settings/controllers/provider_settings_controller.dart';
import 'package:posewear/features/settings/domain/provider_model.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';
import 'package:posewear/features/settings/domain/provider_repository.dart';
import 'package:posewear/features/settings/presentation/provider_editor_page.dart';
import 'package:posewear/features/settings/presentation/provider_search_page.dart';
import 'package:posewear/features/settings/presentation/provider_selection_page.dart';
import 'package:posewear/features/settings/presentation/provider_preset_tile.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  group('DioProviderModelCatalogRepository', () {
    test('loads OpenCode Go models from its official versioned path', () async {
      final adapter = _FakeHttpAdapter(jsonEncode({'data': []}));
      final repository = _repository(adapter);

      await repository.fetchModels(
        providerId: 'opencode-go',
        baseUrl: 'https://opencode.ai/inference/go',
        apiKey: 'demo',
      );

      expect(adapter.requestOptions.uri.path, '/inference/go/v1/models');
      expect(adapter.requestOptions.headers['Authorization'], 'Bearer demo');
    });

    test('reads nested model modalities from OpenCode Go', () async {
      final adapter = _FakeHttpAdapter(
        jsonEncode({
          'data': [
            {
              'id': 'deepseek-v4.1-flash',
              'type': 'chat',
              'modalities': {
                'input': ['text', 'image/png'],
                'output': ['text'],
              },
            },
          ],
        }),
      );
      final repository = _repository(adapter);

      final models = await repository.fetchModels(
        providerId: 'opencode-go',
        baseUrl: 'https://opencode.ai/inference/go',
        apiKey: 'demo',
      );

      expect(models, hasLength(1));
      expect(models.single.id, 'deepseek-v4.1-flash');
      expect(models.single.supportsImageGeneration, isFalse);
      expect(models.single.capabilities, {ProviderModelCapability.text});
    });

    test('reads text, image, and video output capabilities', () async {
      final adapter = _FakeHttpAdapter(
        jsonEncode({
          'data': [
            {
              'id': 'chat-model',
              'modalities': {
                'output': ['text'],
              },
            },
            {
              'id': 'image-model',
              'modalities': {
                'output': ['image'],
              },
            },
            {
              'id': 'video-model',
              'modalities': {
                'output': ['video'],
              },
            },
          ],
        }),
      );
      final repository = _repository(adapter);

      final models = await repository.fetchModels(
        providerId: 'opencode-go',
        baseUrl: 'https://opencode.ai/inference/go',
        apiKey: 'demo',
      );

      expect(models.map((model) => model.capabilities), [
        {ProviderModelCapability.text},
        {ProviderModelCapability.image},
        {ProviderModelCapability.video},
      ]);
    });

    test(
      'reads Gemini models with key in a header and marks image models',
      () async {
        final adapter = _FakeHttpAdapter(
          jsonEncode({
            'models': [
              {
                'name': 'models/gemini-3.1-flash',
                'displayName': 'Gemini Flash',
                'supportedGenerationMethods': ['generateContent'],
              },
              {
                'name': 'models/gemini-3.1-flash-image',
                'displayName': 'Gemini Flash Image',
                'supportedGenerationMethods': ['generateContent'],
              },
            ],
          }),
        );
        final repository = _repository(adapter);

        final models = await repository.fetchModels(
          providerId: 'google-gemini',
          baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
          apiKey: 'demo',
        );

        expect(adapter.requestOptions.uri.path, '/v1beta/models');
        expect(adapter.requestOptions.uri.queryParameters['pageSize'], '1000');
        expect(
          adapter.requestOptions.uri.queryParameters.containsKey('key'),
          isFalse,
        );
        expect(adapter.requestOptions.headers['x-goog-api-key'], 'demo');
        expect(models, hasLength(2));
        expect(models.first.id, 'gemini-3.1-flash');
        expect(models.first.supportsImageGeneration, isFalse);
        expect(models.first.capabilities, {ProviderModelCapability.text});
        expect(models.last.supportsImageGeneration, isTrue);
        expect(models.last.capabilities, {ProviderModelCapability.image});
      },
    );

    test(
      'uses the OpenRouter image catalog and reads output modalities',
      () async {
        final adapter = _FakeHttpAdapter(
          jsonEncode({
            'data': [
              {
                'id': 'bytedance/seedream-4.5',
                'name': 'Seedream 4.5',
                'architecture': {
                  'input_modalities': ['text'],
                  'output_modalities': ['image'],
                },
              },
              {
                'id': 'openai/gpt-4.1',
                'name': 'GPT 4.1',
                'architecture': {
                  'output_modalities': ['text'],
                },
              },
            ],
          }),
        );
        final repository = _repository(adapter);

        final models = await repository.fetchModels(
          providerId: 'openrouter',
          baseUrl: 'https://openrouter.ai/api/v1',
          apiKey: 'demo',
        );

        expect(adapter.requestOptions.uri.path, '/api/v1/images/models');
        expect(adapter.requestOptions.headers['Authorization'], 'Bearer demo');
        expect(models.map((model) => model.capabilities), [
          {ProviderModelCapability.image},
          {ProviderModelCapability.text},
        ]);
      },
    );

    test(
      'recognizes image models from verified provider model families',
      () async {
        final adapter = _FakeHttpAdapter(
          jsonEncode({
            'data': [
              {'id': 'gpt-image-1'},
              {'id': 'gpt-4.1'},
            ],
          }),
        );
        final repository = _repository(adapter);

        final models = await repository.fetchModels(
          providerId: 'openai-images',
          baseUrl: 'https://api.openai.com/v1',
          apiKey: 'demo',
        );

        expect(models.map((model) => model.capabilities), [
          {ProviderModelCapability.image},
          {ProviderModelCapability.text},
        ]);
      },
    );

    test('does not put the API key in a model endpoint query', () async {
      final adapter = _FakeHttpAdapter(jsonEncode({'data': []}));
      final repository = _repository(adapter);

      await repository.fetchModels(
        providerId: 'openai-compatible',
        baseUrl: 'https://images.example.com/v1',
        apiKey: 'demo',
      );

      expect(adapter.requestOptions.uri.query, isEmpty);
      expect(adapter.requestOptions.headers['Authorization'], 'Bearer demo');
    });
  });

  test('provider presets prefill their public Base URL', () {
    const expectedBaseUrls = {
      'opencode-go': 'https://opencode.ai/inference/go',
      'vercel-ai-gateway': 'https://ai-gateway.vercel.sh/v1',
      'modelscope': 'https://api-inference.modelscope.cn/v1',
      'baidu-qianfan': 'https://qianfan.baidubce.com/v2',
    };

    for (final entry in expectedBaseUrls.entries) {
      expect(
        ProviderCatalog.presetById(entry.key)!.createProfile().baseUrl,
        entry.value,
      );
    }
  });

  testWidgets('fetches then selects a model from the provider list', (
    tester,
  ) async {
    Get.testMode = true;
    Get.reset();
    final profile = ProviderProfile(
      id: 'provider-test',
      providerId: 'openai-images',
      name: 'OpenAI Images',
      baseUrl: 'https://api.example.com/v1',
      protocol: 'OpenAI Images API',
      model: '',
      hasApiKey: false,
      supportsImageGeneration: true,
    );
    final modelCatalog = _FakeModelCatalogRepository();
    final controller = ProviderSettingsController(
      _FakeProviderRepository(profile),
      Logger(level: Level.off),
      modelCatalogRepository: modelCatalog,
    );
    Get.put<ProviderSettingsController>(controller);
    await controller.ensureLoaded();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('zh', 'CN'),
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: ProviderEditorPage(profileId: profile.id),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(EditableText);
    expect(fields, findsNWidgets(3));
    expect(find.text('获取模型'), findsOneWidget);
    await tester.enterText(fields.at(1), 'demo');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    expect(modelCatalog.receivedApiKey, 'demo');
    expect(find.text('选择启用模型'), findsOneWidget);
    await tester.tap(find.text('选择启用模型'));
    await tester.pumpAndSettle();
    expect(find.text('Studio Image'), findsOneWidget);
    expect(find.text('图片'), findsOneWidget);
    await tester.tap(find.text('Studio Image'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('启用所选模型'));
    await tester.pumpAndSettle();

    expect(find.text('gpt-image-test'), findsOneWidget);
    expect(find.text('已启用 1 个模型'), findsOneWidget);
    expect(tester.takeException(), isNull);
    Get.reset();
  });

  testWidgets('shows text, image, and video capability tags in model picker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.testMode = true;
    Get.reset();
    const profile = ProviderProfile(
      id: 'provider-capabilities',
      providerId: 'opencode-go',
      name: 'OpenCode Go',
      baseUrl: 'https://opencode.ai/inference/go',
      protocol: 'Gateway API',
      model: '',
      hasApiKey: false,
    );
    final modelCatalog = _FakeModelCatalogRepository(const [
      ProviderModel(
        id: 'text-model',
        name: 'Text Studio',
        capabilities: {ProviderModelCapability.text},
        inputCapabilities: {ProviderModelInputCapability.image},
      ),
      ProviderModel(
        id: 'image-model',
        name: 'Image Studio',
        capabilities: {ProviderModelCapability.image},
      ),
      ProviderModel(
        id: 'video-model',
        name: 'Video Studio',
        capabilities: {ProviderModelCapability.video},
      ),
      ProviderModel(
        id: 'unknown-model',
        name: 'Unknown Studio',
        capabilities: {},
      ),
    ]);
    final controller = ProviderSettingsController(
      _FakeProviderRepository(profile),
      Logger(level: Level.off),
      modelCatalogRepository: modelCatalog,
    );
    Get.put<ProviderSettingsController>(controller);
    await controller.ensureLoaded();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('zh', 'CN'),
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: const ProviderEditorPage(profileId: 'provider-capabilities'),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(1), 'demo');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    await tester.tap(find.text('选择启用模型'));
    await tester.pumpAndSettle();

    expect(find.text('Text Studio'), findsOneWidget);
    expect(find.text('Image Studio'), findsOneWidget);
    expect(find.text('Video Studio'), findsOneWidget);
    expect(find.text('Unknown Studio'), findsOneWidget);
    expect(find.text('文本'), findsOneWidget);
    expect(find.text('图片'), findsOneWidget);
    expect(find.text('视频'), findsOneWidget);
    expect(find.text('识图'), findsOneWidget);
    expect(find.text('能力未声明'), findsOneWidget);
    await tester.tap(find.text('Text Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Image Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('启用所选模型'));
    await tester.pumpAndSettle();
    expect(find.text('已启用 2 个模型'), findsOneWidget);
    expect(tester.takeException(), isNull);
    Get.reset();
  });

  testWidgets('provider directory search opens a filtered search page', (
    tester,
  ) async {
    Get.testMode = true;
    Get.reset();
    final profile = ProviderProfile(
      id: 'provider-test',
      providerId: 'openai-images',
      name: 'OpenAI Images',
      baseUrl: 'https://api.openai.com/v1',
      protocol: 'OpenAI Images API',
      model: '',
      hasApiKey: false,
      supportsImageGeneration: true,
    );
    final controller = ProviderSettingsController(
      _FakeProviderRepository(profile),
      Logger(level: Level.off),
    );
    Get.put<ProviderSettingsController>(controller);
    await controller.ensureLoaded();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('zh', 'CN'),
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        getPages: [
          GetPage(
            name: AppRoutes.providerSearch,
            page: () => const ProviderSearchPage(),
          ),
        ],
        home: const ProviderSelectionPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('官方厂商'), findsNothing);
    expect(find.text('共 32 家'), findsNothing);
    await tester.tap(find.bySemanticsLabel('搜索服务商'));
    await tester.pumpAndSettle();

    expect(find.byType(ProviderSearchPage), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'OpenCode Go');
    await tester.pumpAndSettle();
    expect(find.byType(ProviderPresetTile), findsOneWidget);
    expect(find.text('OpenCode Go'), findsNWidgets(2));
    expect(find.text('OpenAI Images'), findsNothing);
    expect(tester.takeException(), isNull);
    Get.reset();
  });
}

DioProviderModelCatalogRepository _repository(_FakeHttpAdapter adapter) =>
    DioProviderModelCatalogRepository(
      dio: Dio()..httpClientAdapter = adapter,
      logger: Logger(level: Level.off),
    );

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.body);

  final String body;
  late RequestOptions requestOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestOptions = options;
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeModelCatalogRepository implements ProviderModelCatalogRepository {
  _FakeModelCatalogRepository([
    this.models = const [
      ProviderModel(
        id: 'gpt-image-test',
        name: 'Studio Image',
        capabilities: {ProviderModelCapability.image},
      ),
    ],
  ]);

  final List<ProviderModel> models;
  String? receivedApiKey;

  @override
  Future<List<ProviderModel>> fetchModels({
    required String providerId,
    required String baseUrl,
    required String apiKey,
  }) async {
    receivedApiKey = apiKey;
    return models;
  }
}

class _FakeProviderRepository implements ProviderRepository {
  _FakeProviderRepository(this.profile);

  final ProviderProfile profile;

  @override
  Future<ProviderAddResult> addProfile(ProviderProfile value) async =>
      ProviderAddResult(profile: value, wasAdded: true);

  @override
  Future<ProviderProfile> createCustomProfile({
    required String baseUrl,
  }) async => profile;

  @override
  Future<void> deleteProfile(ProviderProfile value) async {}

  @override
  Future<List<ProviderProfile>> loadProfiles() async => [profile];

  @override
  Future<String?> readApiKey(ProviderProfile value) async => null;

  @override
  Future<ProviderProfile> saveProfile(
    ProviderProfile value, {
    required String apiKey,
  }) async => value.copyWith(hasApiKey: apiKey.isNotEmpty);
}
