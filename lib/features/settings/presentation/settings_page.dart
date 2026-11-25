import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/app/theme_controller.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../data/providers/provider_catalog.dart';
import '../../../data/providers/provider_profile.dart';
import '../controllers/provider_settings_controller.dart';
import 'provider_brand_logo.dart';
import '../../home/controllers/home_controller.dart';

class SettingsPage extends GetView<ProviderSettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: Get.find<HomeController>().returnToMyOverview,
        title: Text(
          'settings_title'.tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverToBoxAdapter(child: _buildAppearance(context)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              sliver: SliverToBoxAdapter(child: _buildProviderSetup(context)),
            ),
            if (controller.profiles.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                sliver: SliverList.builder(
                  itemCount: controller.profiles.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ProviderRow(profile: controller.profiles[index]),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: 84 + bottomInset)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppearance(BuildContext context) {
    final theme = Get.find<ThemeController>();
    return Column(
      children: [
        Obx(
          () => _SettingsCard(
            title: 'settings_appearance'.tr,
            child: _segmentedBar(
              context,
              labels: ['theme_system'.tr, 'theme_light'.tr, 'theme_dark'.tr],
              value: switch (theme.themeMode.value) {
                ThemeMode.light => 1,
                ThemeMode.dark => 2,
                _ => 0,
              },
              onChanged: (index) => theme.setThemeMode(switch (index) {
                1 => ThemeMode.light,
                2 => ThemeMode.dark,
                _ => ThemeMode.system,
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => _SettingsCard(
            title: 'settings_language'.tr,
            child: _segmentedBar(
              context,
              labels: ['language_zh'.tr, 'language_en'.tr],
              value: theme.locale.value.languageCode == 'en' ? 1 : 0,
              onChanged: (index) => theme.setLocale(
                index == 1
                    ? const Locale('en', 'US')
                    : const Locale('zh', 'CN'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _segmentedBar(
    BuildContext context, {
    required List<String> labels,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    final baseTheme = Theme.of(context);
    final tabBarTheme = TTabBarThemeData(
      barHeight: 48,
      selectedBgColor: context.tTheme.brandColor,
      backgroundColor: context.tTheme.bgColorSecondaryContainer,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Theme(
        data: baseTheme.copyWith(extensions: [tabBarTheme]),
        child: TTabBar(
          type: TTabBarType.text,
          style: TTabBarStyle.filled,
          itemStyle: TTabBarItemStyle.label,
          useSafeArea: false,
          value: value,
          indicatorAnimation: TTabBarIndicatorAnimation.linear,
          onChanged: onChanged,
          navigationTabs: [
            for (final label in labels)
              TTabBarItemConfig(
                tabText: label,
                selectTabTextStyle: const TextStyle(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderSetup(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: context.tTheme.componentStroke),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'settings_providers'.tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'settings_provider_help'.tr,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tTheme.textColorSecondary),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: TButton(
            size: TButtonSize.large,
            colorPreset: TButtonColorPreset.primary,
            child: Text('provider_add_single'.tr),
            onPressed: () => Get.toNamed(AppRoutes.providerSelect),
          ),
        ),
        if (controller.profiles.isEmpty) ...[
          const SizedBox(height: 16),
          _buildEmptyProviders(context),
        ],
      ],
    ),
  );

  Widget _buildEmptyProviders(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: context.tTheme.bgColorSecondaryContainer,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        PoseWearGlyph(
          Assets.icons.provider,
          size: 30,
          color: context.tTheme.textColorPlaceholder,
        ),
        const SizedBox(height: 10),
        Text(
          'provider_empty'.tr,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tTheme.textColorSecondary),
        ),
      ],
    ),
  );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: context.tTheme.componentStroke),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({required this.profile});

  final ProviderProfile profile;

  @override
  Widget build(BuildContext context) {
    final preset = ProviderCatalog.presetById(profile.providerId);
    final name =
        preset?.displayName ??
        (profile.isCustom ? 'provider_custom'.tr : profile.name);
    return Material(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(14),
      child: TCell(
        title: Text(name),
        subtitle: Text(
          profile.model.isEmpty ? 'provider_model'.tr : profile.model,
        ),
        note: TTag(
          profile.isReady
              ? 'provider_ready'.tr
              : profile.supportsImageGeneration
              ? 'provider_pending'.tr
              : 'provider_image_unsupported'.tr,
          icon: null,
          needCloseIcon: false,
          colorPreset: profile.isReady
              ? TTagColorPreset.success
              : TTagColorPreset.warning,
          variant: TTagVariant.light,
          size: TTagSize.small,
        ),
        prefix: ProviderBrandLogo(
          logoKey: preset?.logoKey ?? 'openai',
          label: name,
          size: 40,
        ),
        arrow: false,
        trailing: PoseWearGlyph(
          Assets.icons.chevronRight,
          color: context.tTheme.textColorPlaceholder,
        ),
        onTap: () => Get.toNamed(AppRoutes.providerEdit, arguments: profile.id),
      ),
    );
  }
}
