import 'dart:ui';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../gallery/presentation/gallery_page.dart';
import '../../gallery/presentation/material_library_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../controllers/home_controller.dart';

class HomeShellPage extends GetView<HomeController> {
  const HomeShellPage({super.key});

  static const _mainPages = [
    GalleryPage(),
    MaterialLibraryPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) => Obx(
    () => PopScope<Object?>(
      canPop: controller.selectedIndex.value == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.handleSystemBack();
      },
      child: Scaffold(
        backgroundColor: context.tTheme.bgColorPage,
        body: Stack(
          fit: StackFit.expand,
          children: [
            IndexedStack(
              index: controller.selectedIndex.value,
              children: _mainPages,
            ),
            Builder(builder: _buildFloatingDock),
          ],
        ),
      ),
    ),
  );

  Widget _buildFloatingDock(BuildContext context) {
    final safeInsets = MediaQuery.viewPaddingOf(context);
    final reduceMotion = MotionTokens.shouldReduce(context);
    return Positioned(
      left: 12 + safeInsets.left,
      right: 12 + safeInsets.right,
      bottom: safeInsets.bottom + 10,
      child: SizedBox(
        height: 60,
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: constraints.maxWidth * 0.60,
                height: 60,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.tTheme.bgColorContainer.withValues(
                          alpha: 0.54,
                        ),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: context.tTheme.componentStroke.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      child: Theme(
                        data: _floatingTabTheme(context),
                        child: TTabBar(
                          type: TTabBarType.iconText,
                          // The parent supplies the floating capsule surface. Filled
                          // removes TTabBar's extra 16px capsule margins so each
                          // tab receives a wider touch target.
                          style: TTabBarStyle.filled,
                          itemStyle: TTabBarItemStyle.label,
                          iconTextLayout: TTabBarIconTextLayout.stacked,
                          useSafeArea: false,
                          indicatorAnimation: TTabBarIndicatorAnimation.elastic,
                          animationDuration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 340),
                          value: controller.selectedIndex.value,
                          onChanged: controller.selectTab,
                          navigationTabs: [
                            TTabBarItemConfig(
                              tabText: 'nav_gallery'.tr,
                              selectedIcon: PoseWearGlyph(
                                Assets.icons.gallery,
                                color: context.tTheme.brandColor,
                              ),
                              unselectedIcon: PoseWearGlyph(
                                Assets.icons.gallery,
                                color: context.tTheme.textColorSecondary,
                              ),
                            ),
                            TTabBarItemConfig(
                              tabText: 'nav_library'.tr,
                              selectedIcon: PoseWearGlyph(
                                Assets.icons.layers,
                                color: context.tTheme.brandColor,
                              ),
                              unselectedIcon: PoseWearGlyph(
                                Assets.icons.layers,
                                color: context.tTheme.textColorSecondary,
                              ),
                            ),
                            TTabBarItemConfig(
                              tabText: 'nav_settings'.tr,
                              selectedIcon: PoseWearGlyph(
                                Assets.icons.settings,
                                color: context.tTheme.brandColor,
                              ),
                              unselectedIcon: PoseWearGlyph(
                                Assets.icons.settings,
                                color: context.tTheme.textColorSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox.square(
                dimension: 56,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.tTheme.brandColor.withValues(
                          alpha: 0.15,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.tTheme.brandColor.withValues(
                            alpha: 0.32,
                          ),
                        ),
                      ),
                      child: Tooltip(
                        message: 'nav_studio'.tr,
                        child: Semantics(
                          button: true,
                          label: 'nav_studio'.tr,
                          child: TButton(
                            size: TButtonSize.large,
                            shape: TButtonShape.circle,
                            variant: TButtonVariant.text,
                            colorPreset: TButtonColorPreset.primary,
                            style: ButtonStyle(
                              padding: const WidgetStatePropertyAll(
                                EdgeInsets.zero,
                              ),
                              minimumSize: const WidgetStatePropertyAll(
                                Size.square(56),
                              ),
                              fixedSize: const WidgetStatePropertyAll(
                                Size.square(56),
                              ),
                              alignment: Alignment.center,
                            ),
                            child: Center(
                              child: PoseWearArtwork(
                                asset: Assets.icons.tryOnEntry,
                                size: 38,
                              ),
                            ),
                            onPressed: () =>
                                Get.toNamed<void>(AppRoutes.studio),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ThemeData _floatingTabTheme(BuildContext context) {
    final theme = Theme.of(context);
    final extensions = theme.extensions.values
        .where((extension) => extension is! TTabBarThemeData)
        .toList();
    extensions.add(
      TTabBarThemeData(
        barHeight: 60,
        selectedBgColor: context.tTheme.brandColorLight.withValues(alpha: 0.82),
        unselectedBgColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        dividerHeight: 0,
      ),
    );
    return theme.copyWith(extensions: extensions);
  }
}
