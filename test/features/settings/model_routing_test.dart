import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/core/app/theme_controller.dart';
import 'package:posewear/features/home/controllers/home_controller.dart';
import 'package:posewear/features/settings/domain/appearance_repository.dart';
import 'package:posewear/features/settings/controllers/provider_settings_controller.dart';
import 'package:posewear/features/settings/domain/model_routing_preferences.dart';
import 'package:posewear/features/settings/domain/model_routing_repository.dart';
import 'package:posewear/features/settings/domain/model_selection.dart';
import 'package:posewear/features/settings/domain/provider_model.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';
import 'package:posewear/features/settings/domain/provider_repository.dart';
import 'package:posewear/features/settings/presentation/ai_support_settings_page.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  tearDown(Get.reset);

  test('default text and image models only accept enabled models', () async {
    final repository = _ProviderRepository([_profile]);
    final routing = _MemoryRoutingRepository();
    final controller = ProviderSettingsController(
      repository,
      Logger(level: Level.off),
      modelRoutingRepository: routing,
    );

    await controller.load();

    expect(
      controller.defaultImageModel.value,
      const ModelSelection(profileId: 'routing', modelId: 'image-model'),
    );
    expect(
      controller.defaultTextModel.value,
      const ModelSelection(profileId: 'routing', modelId: 'vision-text'),
    );

    await controller.setDefaultImageModel(
      const ModelSelection(profileId: 'routing', modelId: 'vision-text'),
    );
    await controller.setDefaultTextModel(
      const ModelSelection(profileId: 'routing', modelId: 'not-enabled'),
    );

    expect(controller.defaultImageModel.value?.modelId, 'image-model');
    expect(controller.defaultTextModel.value?.modelId, 'vision-text');
  });

  test('prompt optimization requires a configured vision text model', () async {
    final routing = _MemoryRoutingRepository(
      const ModelRoutingPreferences(
        defaultTextModel: ModelSelection(
          profileId: 'routing',
          modelId: 'plain-text',
        ),
        defaultImageModel: ModelSelection(
          profileId: 'routing',
          modelId: 'image-model',
        ),
        optimizePromptWithTextModel: true,
      ),
    );
    final controller = ProviderSettingsController(
      _ProviderRepository([_profile]),
      Logger(level: Level.off),
      modelRoutingRepository: routing,
    );

    await controller.load();
    expect(controller.optimizePromptWithTextModel.value, isFalse);
    expect(controller.isPromptOptimizationActive, isFalse);

    await controller.setDefaultTextModel(
      const ModelSelection(profileId: 'routing', modelId: 'vision-text'),
    );
    await controller.setPromptOptimizationEnabled(true);

    expect(controller.isPromptOptimizationActive, isTrue);
    expect(routing.value.optimizePromptWithTextModel, isTrue);
    expect(
      routing.value.defaultTextModel,
      const ModelSelection(profileId: 'routing', modelId: 'vision-text'),
    );

    await controller.setDefaultTextModel(
      const ModelSelection(profileId: 'routing', modelId: 'plain-text'),
    );
    expect(controller.optimizePromptWithTextModel.value, isFalse);
    expect(routing.value.optimizePromptWithTextModel, isFalse);
  });

  test(
    'enabled image models must belong to an image-capable profile',
    () async {
      final controller = ProviderSettingsController(
        _ProviderRepository([_profile]),
        Logger(level: Level.off),
      );

      await controller.load();
      expect(controller.enabledImageModels.map((target) => target.model.id), [
        'image-model',
      ]);
      expect(controller.enabledTextModels.map((target) => target.model.id), [
        'vision-text',
        'plain-text',
      ]);
      expect(controller.visionTextModels.map((target) => target.model.id), [
        'vision-text',
      ]);
    },
  );

  testWidgets('AI support shows enabled defaults and the optimization switch', (
    tester,
  ) async {
    Get.testMode = true;
    tester.view.physicalSize = const Size(360, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final logger = Logger(level: Level.off);
    final controller = ProviderSettingsController(
      _ProviderRepository(const [_profile]),
      logger,
    );
    final theme = ThemeController(_AppearanceRepository(), logger);
    await controller.load();
    Get.put<ProviderSettingsController>(controller);
    Get.put<ThemeController>(theme);
    Get.put<HomeController>(HomeController());

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('zh', 'CN'),
        fallbackLocale: const Locale('zh', 'CN'),
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: const AiSupportSettingsPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('默认模型'), findsOneWidget);
    expect(find.text('默认文本模型'), findsOneWidget);
    expect(find.text('默认生图模型'), findsOneWidget);
    expect(find.text('先生成详细提示词'), findsOneWidget);
    expect(find.text('Vision text'), findsOneWidget);
    expect(find.text('Image model'), findsOneWidget);

    final promptSwitch = tester.widget<TSwitch>(find.byType(TSwitch));
    expect(promptSwitch.value, isFalse);
    expect(promptSwitch.onChanged, isNotNull);
    await tester.tap(find.byType(TSwitch));
    await tester.pumpAndSettle();
    expect(controller.isPromptOptimizationActive, isTrue);

    await tester.ensureVisible(find.text('默认文本模型'));
    await tester.tap(find.text('默认文本模型'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('default-model-routing-vision-text')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('default-model-routing-plain-text')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('default-model-routing-image-model')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('default-model-routing-plain-text')),
    );
    await tester.pumpAndSettle();
    expect(controller.defaultTextModel.value?.modelId, 'plain-text');
    expect(controller.optimizePromptWithTextModel.value, isFalse);
    expect(tester.takeException(), isNull);
  });
}

const _profile = ProviderProfile(
  id: 'routing',
  providerId: 'openai-images',
  name: 'Routing provider',
  baseUrl: 'https://api.example.com/v1',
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
      id: 'vision-text',
      name: 'Vision text',
      capabilities: {ProviderModelCapability.text},
      inputCapabilities: {ProviderModelInputCapability.image},
    ),
    ProviderModelConfig(
      id: 'plain-text',
      name: 'Plain text',
      capabilities: {ProviderModelCapability.text},
    ),
  ],
);

class _MemoryRoutingRepository implements ModelRoutingRepository {
  _MemoryRoutingRepository([this.value = const ModelRoutingPreferences()]);

  ModelRoutingPreferences value;

  @override
  Future<ModelRoutingPreferences> load() async => value;

  @override
  Future<void> save(ModelRoutingPreferences preferences) async {
    value = preferences;
  }
}

class _ProviderRepository implements ProviderRepository {
  _ProviderRepository(this.profiles);

  final List<ProviderProfile> profiles;

  @override
  Future<ProviderAddResult> addProfile(ProviderProfile profile) async =>
      ProviderAddResult(profile: profile, wasAdded: true);

  @override
  Future<ProviderProfile> createCustomProfile({
    required String baseUrl,
  }) async => profiles.first;

  @override
  Future<void> deleteProfile(ProviderProfile profile) async {}

  @override
  Future<List<ProviderProfile>> loadProfiles() async => profiles;

  @override
  Future<String?> readApiKey(ProviderProfile profile) async => 'test-key';

  @override
  Future<ProviderProfile> saveProfile(
    ProviderProfile profile, {
    required String apiKey,
  }) async => profile.copyWith(hasApiKey: true);
}

class _AppearanceRepository implements AppearanceRepository {
  @override
  Future<Locale> loadLocale() async => const Locale('zh', 'CN');

  @override
  Future<ThemeMode> loadThemeMode() async => ThemeMode.system;

  @override
  Future<void> saveLocale(Locale locale) async {}

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {}
}
