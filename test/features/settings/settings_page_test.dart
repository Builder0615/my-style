import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/core/app/theme_controller.dart';
import 'package:posewear/features/settings/controllers/provider_settings_controller.dart';
import 'package:posewear/features/settings/domain/appearance_repository.dart';
import 'package:posewear/features/settings/domain/provider_model.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';
import 'package:posewear/features/settings/domain/provider_repository.dart';
import 'package:posewear/features/settings/presentation/settings_page.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('settings only shows preference and app entry points', (
    tester,
  ) async {
    await _pumpSettings(tester);

    expect(find.byKey(const ValueKey('settings-page-title')), findsOneWidget);
    expect(find.text('设置'), findsOneWidget);
    expect(find.text('个性化'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme-entry')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-language-entry')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('settings-ai-entry')), findsOneWidget);
    expect(find.text('应用'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-privacy-entry')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('settings-about-entry')), findsOneWidget);
    expect(find.text('1 家 · 已就绪'), findsOneWidget);

    expect(find.text('默认模型'), findsNothing);
    expect(find.text('图像生成服务商'), findsNothing);
    expect(find.text('添加此服务商'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme and language entries match their TDesign sheet designs', (
    tester,
  ) async {
    final harness = await _pumpSettings(tester);

    await tester.tap(find.byKey(const ValueKey('settings-theme-entry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-theme-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-option-system')), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-option-light')), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-option-dark')), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-sheet-cancel')), findsOneWidget);
    expect(find.text('选择 My Style 的显示外观'), findsOneWidget);
    expect(find.text('始终使用浅色主题'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('theme-option-dark')));
    await tester.pumpAndSettle();
    expect(harness.theme.themeMode.value, ThemeMode.dark);

    await tester.tap(find.byKey(const ValueKey('settings-language-entry')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settings-language-sheet')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('language-option-zhHans')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('language-option-en')), findsOneWidget);
    expect(find.byKey(const ValueKey('language-sheet-cancel')), findsOneWidget);
    expect(find.text('选择 My Style 的界面语言'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Chinese (Simplified)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language-sheet-cancel')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('privacy entry opens a TDesign information dialog', (
    tester,
  ) async {
    await _pumpSettings(tester);

    await tester.tap(find.byKey(const ValueKey('settings-privacy-entry')));
    await tester.pumpAndSettle();

    expect(find.text('隐私与数据'), findsWidgets);
    expect(find.textContaining('素材浏览不需要 AI 服务'), findsOneWidget);
    expect(find.text('知道了'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('about entry uses a concise centered product summary', (
    tester,
  ) async {
    await _pumpSettings(tester);

    await tester.tap(find.byKey(const ValueKey('settings-about-entry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-about-dialog')), findsOneWidget);
    expect(find.text('My Style'), findsOneWidget);
    expect(find.text('发现穿搭灵感，生成属于你的造型。\n内容与偏好只保存在本机。'), findsOneWidget);
    expect(find.text('知道了'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<_SettingsHarness> _pumpSettings(WidgetTester tester) async {
  Get.testMode = true;
  tester.view.physicalSize = const Size(360, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final logger = Logger(level: Level.off);
  final providerController = ProviderSettingsController(
    _ProviderRepository(const [_readyProfile]),
    logger,
  );
  final theme = ThemeController(_AppearanceRepository(), logger);
  await providerController.load();
  await theme.load();
  Get.put<ProviderSettingsController>(providerController);
  Get.put<ThemeController>(theme);

  await tester.pumpWidget(
    GetMaterialApp(
      translations: AppTranslations(),
      locale: const Locale('zh', 'CN'),
      fallbackLocale: const Locale('zh', 'CN'),
      theme: TThemeBuilder.light(TThemeData.defaultData()),
      home: const SettingsPage(),
    ),
  );
  await tester.pumpAndSettle();
  return _SettingsHarness(theme: theme);
}

class _SettingsHarness {
  const _SettingsHarness({required this.theme});

  final ThemeController theme;
}

const _readyProfile = ProviderProfile(
  id: 'settings-ready',
  providerId: 'openai-images',
  name: 'OpenAI Images',
  baseUrl: 'https://api.example.com/v1',
  protocol: 'OpenAI Images API',
  model: 'gpt-image-1',
  hasApiKey: true,
  supportsImageGeneration: true,
  enabledModels: [
    ProviderModelConfig(
      id: 'gpt-image-1',
      name: 'GPT Image',
      capabilities: {ProviderModelCapability.image},
    ),
  ],
);

class _ProviderRepository implements ProviderRepository {
  const _ProviderRepository(this.profiles);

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
