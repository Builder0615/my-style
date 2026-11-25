import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'app_translations.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'theme_controller.dart';

class PoseWearApp extends StatelessWidget {
  const PoseWearApp({required this.initialBinding, super.key});

  final Bindings initialBinding;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeController>();
    final designTokens = TThemeData.defaultData();
    final lightTheme = _withComponentThemes(TThemeBuilder.light(designTokens));
    final darkTheme = _withComponentThemes(TThemeBuilder.dark(designTokens));

    return Obx(
      () => GetMaterialApp(
        title: 'My Style',
        initialBinding: initialBinding,
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: controller.themeMode.value,
        locale: controller.locale.value,
        fallbackLocale: const Locale('zh', 'CN'),
        translations: AppTranslations(),
        initialRoute: AppRoutes.home,
        getPages: AppPages.pages,
        builder: (context, child) {
          final platformBrightness =
              MediaQuery.maybeOf(context)?.platformBrightness ??
              WidgetsBinding.instance.platformDispatcher.platformBrightness;
          final isDark = switch (controller.themeMode.value) {
            ThemeMode.dark => true,
            ThemeMode.light => false,
            ThemeMode.system => platformBrightness == Brightness.dark,
          };
          final iconBrightness = isDark ? Brightness.light : Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: iconBrightness,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarDividerColor: Colors.transparent,
              systemNavigationBarIconBrightness: iconBrightness,
              systemNavigationBarContrastEnforced: false,
              systemStatusBarContrastEnforced: false,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  ThemeData _withComponentThemes(ThemeData base) {
    final tokens = base.extension<TThemeData>() ?? TThemeData.defaultData();
    final isDark = base.brightness == Brightness.dark;
    return base
        .mergeExtension(
          TSkeletonThemeData(
            blockColor: Color.lerp(
              tokens.bgColorContainer,
              tokens.componentStroke,
              isDark ? .55 : .16,
            ),
            highlightColor: Color.lerp(
              tokens.bgColorContainer,
              tokens.componentStroke,
              isDark ? .82 : .08,
            ),
            borderRadius: tokens.radiusSmall,
          ),
        )
        .mergeExtension(
          const TInputThemeData(
            borderRadius: 14,
            borderWidth: 1,
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        );
  }
}
