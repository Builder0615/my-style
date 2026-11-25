import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../data/providers/provider_catalog.dart';
import '../controllers/provider_settings_controller.dart';
import 'provider_preset_tile.dart';
import 'provider_search_page.dart';

class ProviderSelectionPage extends GetView<ProviderSettingsController> {
  const ProviderSelectionPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tTheme.bgColorPage,
    appBar: PoseWearAppBar(
      onBack: () => Get.back<void>(),
      title: Text(
        'provider_select_title'.tr,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: HeroMode(
            enabled: !MotionTokens.shouldReduce(context),
            child: Hero(
              tag: ProviderSearchPage.heroTag,
              child: PoseWearIconButton(
                asset: Assets.icons.search,
                semanticLabel: 'provider_search_action'.tr,
                onPressed: () {
                  controller.updateProviderSearch('');
                  Get.toNamed<void>(AppRoutes.providerSearch);
                },
                color: context.tTheme.textColorPrimary,
              ),
            ),
          ),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            itemCount: ProviderCatalog.presets
                .where((preset) => preset.id != 'openai-compatible')
                .length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final preset = ProviderCatalog.presets
                  .where((preset) => preset.id != 'openai-compatible')
                  .elementAt(index);
              return ProviderPresetTile(
                preset: preset,
                onTap: () => _addProvider(context, preset),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            10 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: _CustomApiEntry(
            onTap: () => Get.toNamed<void>(AppRoutes.providerCustom),
          ),
        ),
      ],
    ),
  );

  Future<void> _addProvider(BuildContext context, ProviderPreset preset) async {
    try {
      final result = await controller.addPreset(preset);
      if (!context.mounted) return;
      if (!result.wasAdded) {
        TToast.showText('provider_already_added'.tr, context: context);
      }
      await Get.toNamed<void>(
        AppRoutes.providerEdit,
        arguments: result.profile.id,
      );
    } catch (_) {
      if (context.mounted) {
        TToast.showText('provider_add_error'.tr, context: context);
      }
    }
  }
}

class _CustomApiEntry extends StatelessWidget {
  const _CustomApiEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.bgColorContainer,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.tTheme.bgColorSecondaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                'API',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: context.tTheme.brandColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'provider_custom_card_title'.tr,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            PoseWearGlyph(
              Assets.icons.chevronRight,
              size: 18,
              color: context.tTheme.textColorPlaceholder,
            ),
          ],
        ),
      ),
    ),
  );
}
