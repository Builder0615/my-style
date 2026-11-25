import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:posewear/core/app/app_translations.dart';
import 'package:posewear/features/home/controllers/home_controller.dart';
import 'package:posewear/features/home/presentation/my_page.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  Widget app(Locale locale) => GetMaterialApp(
    translations: AppTranslations(),
    locale: locale,
    fallbackLocale: const Locale('zh', 'CN'),
    theme: TThemeBuilder.light(TThemeData.defaultData()),
    home: const MyPage(),
  );

  testWidgets('shows the short My page title in Chinese', (tester) async {
    Get.testMode = true;
    Get.put<HomeController>(HomeController());

    await tester.pumpWidget(app(const Locale('zh', 'CN')));
    await tester.pumpAndSettle();

    final title = find.byKey(const ValueKey('my-page-title'));
    expect(title, findsOneWidget);
    expect(tester.widget<Text>(title).data, '我的');
    expect(find.text('我的灵感'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the short My page title in English', (tester) async {
    Get.testMode = true;
    Get.put<HomeController>(HomeController());

    await tester.pumpWidget(app(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    final title = find.byKey(const ValueKey('my-page-title'));
    expect(title, findsOneWidget);
    expect(tester.widget<Text>(title).data, 'My');
    expect(find.text('My Inspiration'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
