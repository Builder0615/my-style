import 'package:get/get.dart';

import '../../../features/gallery/presentation/gallery_detail_page.dart';
import '../../../features/gallery/presentation/gallery_search_page.dart';
import '../../../features/home/presentation/home_shell.dart';
import '../../../features/settings/presentation/ai_support_settings_page.dart';
import '../../../features/settings/presentation/custom_provider_page.dart';
import '../../../features/settings/presentation/provider_editor_page.dart';
import '../../../features/settings/presentation/provider_search_page.dart';
import '../../../features/settings/presentation/provider_selection_page.dart';
import '../../../features/studio/presentation/studio_page.dart';
import '../../../features/studio/presentation/try_on_result_page.dart';
import '../../design_system/motion_tokens.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.home, page: () => const HomeShellPage()),
    GetPage(
      name: AppRoutes.settingsAi,
      page: () => const AiSupportSettingsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
    GetPage(
      name: AppRoutes.studio,
      page: () => const StudioPage(),
      transition: Transition.rightToLeft,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
    GetPage(
      name: AppRoutes.studioResult,
      page: () => const TryOnResultPage(),
      transition: Transition.rightToLeft,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
    GetPage(
      name: AppRoutes.gallerySearch,
      page: () => const GallerySearchPage(),
      transition: Transition.fadeIn,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
    GetPage(
      name: AppRoutes.catalogDetail,
      page: () => GalleryDetailPage(assetId: Get.arguments as String),
    ),
    GetPage(
      name: AppRoutes.providerEdit,
      page: () => ProviderEditorPage(profileId: Get.arguments as String),
    ),
    GetPage(
      name: AppRoutes.providerSelect,
      page: () => const ProviderSelectionPage(),
      transition: Transition.fadeIn,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
    GetPage(
      name: AppRoutes.providerSearch,
      page: () => const ProviderSearchPage(),
      transition: Transition.fadeIn,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
    GetPage(
      name: AppRoutes.providerCustom,
      page: () => const CustomProviderPage(),
      transition: Transition.fadeIn,
      transitionDuration: MotionTokens.routeEnterDuration,
      curve: MotionTokens.routeCurve,
    ),
  ];
}
