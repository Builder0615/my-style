import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../gallery/controllers/gallery_controller.dart';
import '../../gallery/presentation/catalog_asset_card.dart';
import '../../gallery/presentation/catalog_image_preview.dart';
import '../../settings/presentation/settings_page.dart';
import 'generation_history_page.dart';
import '../controllers/home_controller.dart';

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    return Obx(() {
      final destination = home.myDestination.value;
      return switch (destination) {
        MyDestination.overview => const _MyOverviewPage(),
        MyDestination.favorites => const _AssetCollectionPage(isRecent: false),
        MyDestination.recent => const _AssetCollectionPage(isRecent: true),
        MyDestination.promptMix => const _PromptMixPage(),
        MyDestination.history => const GenerationHistoryPage(),
        MyDestination.settings => const SettingsPage(),
      };
    });
  }
}

class _MyOverviewPage extends StatelessWidget {
  const _MyOverviewPage();

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          20,
          12 + MediaQuery.viewPaddingOf(context).top,
          20,
          18,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            'my_title'.tr,
            key: const ValueKey('my-page-title'),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: _ShortcutCard(
                  icon: Assets.icons.history,
                  label: 'my_recent'.tr,
                  onTap: () => Get.find<HomeController>().openMyDestination(
                    MyDestination.recent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ShortcutCard(
                  icon: Assets.icons.layers,
                  label: 'my_prompt_mix'.tr,
                  onTap: () => Get.find<HomeController>().openMyDestination(
                    MyDestination.promptMix,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              _MenuCell(
                icon: Assets.icons.history,
                title: 'history_title'.tr,
                subtitle: 'history_subtitle'.tr,
                onTap: () => Get.find<HomeController>().openMyDestination(
                  MyDestination.history,
                ),
              ),
              const SizedBox(height: 8),
              _MenuCell(
                icon: Assets.icons.settings,
                title: 'settings_title'.tr,
                subtitle: 'settings_subtitle'.tr,
                onTap: () => Get.find<HomeController>().openMyDestination(
                  MyDestination.settings,
                ),
              ),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: 84 + MediaQuery.viewPaddingOf(context).bottom),
      ),
    ],
  );
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AssetGenImage icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.bgColorSecondaryContainer,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 15),
        child: Column(
          children: [
            PoseWearGlyph(icon, size: 24, color: context.tTheme.brandColor),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MenuCell extends StatelessWidget {
  const _MenuCell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final AssetGenImage icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.bgColorContainer,
    borderRadius: BorderRadius.circular(14),
    child: TCell(
      title: Text(title),
      subtitle: Text(subtitle),
      prefix: PoseWearGlyph(icon, color: context.tTheme.brandColor),
      arrow: false,
      trailing: PoseWearGlyph(
        Assets.icons.chevronRight,
        color: context.tTheme.textColorPlaceholder,
      ),
      onTap: onTap,
    ),
  );
}

class _AssetCollectionPage extends GetView<GalleryController> {
  const _AssetCollectionPage({required this.isRecent});

  final bool isRecent;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: Get.find<HomeController>().returnToMyOverview,
        title: Text(
          (isRecent ? 'my_recent' : 'my_favorites').tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        final assets = isRecent
            ? controller.recentAssets
            : controller.favoriteAssets;
        if (assets.isEmpty) {
          return Center(
            child: Text(
              isRecent ? 'my_empty_recent'.tr : 'my_empty_favorites'.tr,
              textAlign: TextAlign.center,
            ),
          );
        }
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 92 + bottomInset),
          itemCount: assets.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 0.70,
          ),
          itemBuilder: (context, index) => CatalogAssetCard(
            asset: assets[index],
            onImageTap: () => unawaited(
              openCatalogAssetPreview(context, controller, assets[index]),
            ),
            onTap: () {
              controller.recordViewed(assets[index]);
              Get.toNamed(AppRoutes.catalogDetail, arguments: assets[index].id);
            },
          ),
        );
      }),
    );
  }
}

class _PromptMixPage extends GetView<GalleryController> {
  const _PromptMixPage();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: Get.find<HomeController>().returnToMyOverview,
        title: Text(
          'my_prompt_mix'.tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'prompt_mix_hint'.tr,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.tTheme.textColorSecondary),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final assets = controller.favoriteAssets;
              if (assets.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'prompt_mix_empty'.tr,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                itemCount: assets.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.70,
                ),
                itemBuilder: (context, index) {
                  final asset = assets[index];
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CatalogAssetCard(
                          asset: asset,
                          showFavorite: false,
                          onImageTap: () => unawaited(
                            openCatalogAssetPreview(context, controller, asset),
                          ),
                          onTap: () => controller.togglePromptMix(asset),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Obx(() {
                          final selected = controller.promptMixIds.contains(
                            asset.id,
                          );
                          return TButton(
                            size: TButtonSize.small,
                            shape: TButtonShape.circle,
                            variant: TButtonVariant.fill,
                            colorPreset: TButtonColorPreset.light,
                            icon: PoseWearGlyph(
                              selected ? Assets.icons.check : Assets.icons.add,
                              size: 16,
                              color: context.tTheme.brandColor,
                            ),
                            onPressed: () => controller.togglePromptMix(asset),
                          );
                        }),
                      ),
                    ],
                  );
                },
              );
            }),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 6, 20, bottomInset + 84),
            child: SizedBox(
              width: double.infinity,
              child: Obx(
                () => TButton(
                  size: TButtonSize.large,
                  icon: PoseWearGlyph(
                    Assets.icons.garment,
                    color: Colors.white,
                  ),
                  onPressed: controller.promptMixIds.isEmpty
                      ? null
                      : controller.useCombinedPrompts,
                  child: Text(
                    'prompt_mix_use'.trParams({
                      'count': '${controller.promptMixIds.length}',
                    }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
