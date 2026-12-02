import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../core/design_system/provider_model_capability_tags.dart';
import '../../../data/providers/provider_catalog.dart';
import '../../../data/providers/provider_profile.dart';
import '../controllers/provider_settings_controller.dart';
import '../domain/model_selection.dart';
import 'provider_brand_logo.dart';

class AiSupportSettingsPage extends GetView<ProviderSettingsController> {
  const AiSupportSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: Get.back<void>,
        title: Text(
          'ai_support_title'.tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: _SectionTitle(
                  title: 'settings_model_routing'.tr,
                  trailing: TTag(
                    _routingStatusLabel(),
                    icon: null,
                    needCloseIcon: false,
                    variant: TTagVariant.light,
                    colorPreset: controller.defaultImageModel.value == null
                        ? TTagColorPreset.warning
                        : TTagColorPreset.success,
                    size: TTagSize.small,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 9, 20, 0),
              sliver: SliverToBoxAdapter(child: _buildModelRouting(context)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 9),
              sliver: SliverToBoxAdapter(
                child: _SectionTitle(
                  title: 'ai_support_providers'.tr,
                  trailing: TButton(
                    key: const ValueKey('ai-support-add-provider'),
                    size: TButtonSize.small,
                    variant: TButtonVariant.outline,
                    colorPreset: TButtonColorPreset.primary,
                    onPressed: () =>
                        Get.toNamed<void>(AppRoutes.providerSelect),
                    child: Text('ai_support_add_provider'.tr),
                  ),
                ),
              ),
            ),
            if (controller.profiles.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(child: _EmptyProviders()),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: _ProviderGroup(profiles: controller.profiles),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: 32 + bottomInset)),
          ],
        ),
      ),
    );
  }

  String _routingStatusLabel() {
    if (controller.profiles.isEmpty) {
      return 'ai_support_status_empty'.tr;
    }
    final readyCount = controller.profiles.where((profile) {
      return profile.isReady;
    }).length;
    if (readyCount == controller.profiles.length) {
      return 'ai_support_status_ready'.tr;
    }
    return 'ai_support_status_partial'.trParams({
      'ready': '$readyCount',
      'total': '${controller.profiles.length}',
    });
  }

  Widget _buildModelRouting(BuildContext context) {
    final textModels = controller.enabledTextModels;
    final imageModels = controller.enabledImageModels;
    final textTarget = controller.defaultTextTarget;
    final imageTarget = controller.defaultImageTarget;
    final canOptimize =
        (textTarget?.profile.hasRequiredConfiguration ?? false) &&
        (textTarget?.supportsImageInput ?? false);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.tTheme.bgColorContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.tTheme.componentStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'settings_model_routing_help'.tr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.tTheme.textColorSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          _ModelSettingRow(
            key: const ValueKey('ai-default-text-model'),
            label: 'settings_default_text_model'.tr,
            emptyLabel: 'settings_model_no_text_models'.tr,
            target: textTarget,
            onTap: textModels.isEmpty
                ? null
                : () => _showModelTargetPicker(
                    context,
                    titleKey: 'settings_model_choose_text',
                    targets: textModels,
                    selected: controller.defaultTextModel.value,
                    onSelected: controller.setDefaultTextModel,
                  ),
          ),
          const SizedBox(height: 9),
          _ModelSettingRow(
            key: const ValueKey('ai-default-image-model'),
            label: 'settings_default_image_model'.tr,
            emptyLabel: 'settings_model_no_image_models'.tr,
            target: imageTarget,
            onTap: imageModels.isEmpty
                ? null
                : () => _showModelTargetPicker(
                    context,
                    titleKey: 'settings_model_choose_image',
                    targets: imageModels,
                    selected: controller.defaultImageModel.value,
                    onSelected: controller.setDefaultImageModel,
                  ),
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            thickness: 0.5,
            color: context.tTheme.componentStroke,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'settings_prompt_optimization'.tr,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (canOptimize
                              ? 'settings_prompt_optimization_help'
                              : 'settings_prompt_optimization_unavailable')
                          .tr,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.tTheme.textColorSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: TSwitch(
                  key: const ValueKey('ai-prompt-optimization-switch'),
                  value: controller.optimizePromptWithTextModel.value,
                  onChanged: canOptimize
                      ? (value) => unawaited(
                          controller.setPromptOptimizationEnabled(value),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showModelTargetPicker(
    BuildContext context, {
    required String titleKey,
    required List<ProviderModelTarget> targets,
    required ModelSelection? selected,
    required Future<void> Function(ModelSelection?) onSelected,
  }) {
    TPopup.show(
      context,
      options: TPopupOptions.bottom(
        height: MediaQuery.sizeOf(context).height * 0.62,
        radius: 24,
        backgroundColor: context.tTheme.bgColorContainer,
        useSafeArea: false,
        overlay: const TPopupOverlayConfig(
          showOverlay: true,
          closeOnClick: true,
        ),
        child: _ModelTargetPickerPanel(
          title: titleKey.tr,
          targets: targets,
          selected: selected,
          onSelected: (selection) {
            Navigator.maybePop(context);
            unawaited(onSelected(selection));
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ],
  );
}

class _EmptyProviders extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
    decoration: BoxDecoration(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: context.tTheme.componentStroke),
    ),
    child: Column(
      children: [
        PoseWearGlyph(
          Assets.icons.aiSupport,
          size: 42,
          color: context.tTheme.brandColor,
        ),
        const SizedBox(height: 12),
        Text(
          'ai_support_empty_title'.tr,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        Text(
          'ai_support_empty_body'.tr,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.tTheme.textColorSecondary, height: 1.4),
        ),
      ],
    ),
  );
}

class _ProviderGroup extends StatelessWidget {
  const _ProviderGroup({required this.profiles});

  final List<ProviderProfile> profiles;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.bgColorContainer,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.tTheme.componentStroke),
      ),
      child: Column(
        children: [
          for (var index = 0; index < profiles.length; index++) ...[
            _ProviderRow(profile: profiles[index]),
            if (index != profiles.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 68),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: context.tTheme.componentStroke,
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

class _ModelSettingRow extends StatelessWidget {
  const _ModelSettingRow({
    required this.label,
    required this.emptyLabel,
    required this.target,
    required this.onTap,
    super.key,
  });

  final String label;
  final String emptyLabel;
  final ProviderModelTarget? target;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final current = target;
    return Material(
      color: context.tTheme.bgColorSecondaryContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          child: Row(
            children: [
              if (current != null) ...[
                ProviderBrandLogo(
                  logoKey:
                      ProviderCatalog.presetById(current.profile.providerId)
                          ?.logoKey ??
                      'provider',
                  label: _providerName(current.profile),
                  size: 34,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: context.tTheme.textColorSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      current == null
                          ? emptyLabel
                          : _providerName(current.profile),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: current == null
                            ? context.tTheme.textColorPlaceholder
                            : context.tTheme.textColorPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (current != null) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              current.model.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: context.tTheme.textColorSecondary,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: ProviderModelCapabilityTags(
                              capabilities: current.model.capabilities,
                              inputCapabilities:
                                  current.model.inputCapabilities,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                PoseWearGlyph(
                  Assets.icons.chevronRight,
                  size: 17,
                  color: context.tTheme.textColorSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelTargetPickerPanel extends StatelessWidget {
  const _ModelTargetPickerPanel({
    required this.title,
    required this.targets,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<ProviderModelTarget> targets;
  final ModelSelection? selected;
  final ValueChanged<ModelSelection> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        14,
        16,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TButton(
                size: TButtonSize.small,
                variant: TButtonVariant.text,
                onPressed: () => Navigator.maybePop(context),
                child: Text('common_cancel'.tr),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const TDivider(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 7),
              itemCount: targets.length,
              separatorBuilder: (_, _) => const SizedBox(height: 7),
              itemBuilder: (context, index) {
                final target = targets[index];
                final isSelected = target.selection == selected;
                return TButton(
                  key: ValueKey(
                    'default-model-${target.profile.id}-${target.model.id}',
                  ),
                  size: TButtonSize.large,
                  variant: TButtonVariant.text,
                  onPressed: () => onSelected(target.selection),
                  style: ButtonStyle(
                    alignment: Alignment.centerLeft,
                    minimumSize: const WidgetStatePropertyAll(
                      Size.fromHeight(86),
                    ),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? context.tTheme.brandColor
                              : context.tTheme.componentStroke,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                    ),
                    backgroundColor: WidgetStatePropertyAll(
                      isSelected
                          ? context.tTheme.brandColorLight.withValues(
                              alpha: .45,
                            )
                          : context.tTheme.bgColorSecondaryContainer.withValues(
                              alpha: .45,
                            ),
                    ),
                  ),
                  child: Row(
                    children: [
                      ProviderBrandLogo(
                        logoKey:
                            ProviderCatalog.presetById(
                              target.profile.providerId,
                            )?.logoKey ??
                            'provider',
                        label: _providerName(target.profile),
                        size: 38,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_providerName(target.profile)} · ${target.model.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              target.model.id,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: context.tTheme.textColorSecondary,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            ProviderModelCapabilityTags(
                              capabilities: target.model.capabilities,
                              inputCapabilities: target.model.inputCapabilities,
                            ),
                          ],
                        ),
                      ),
                      if (!target.profile.hasRequiredConfiguration)
                        TTag(
                          'settings_model_incomplete'.tr,
                          icon: null,
                          needCloseIcon: false,
                          variant: TTagVariant.light,
                          colorPreset: TTagColorPreset.warning,
                          size: TTagSize.small,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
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
    return TCell(
      title: Text(name),
      subtitle: Text(
        profile.effectiveEnabledModels.isEmpty
            ? 'provider_model_enabled_empty'.tr
            : profile.effectiveEnabledModels
                  .map((model) => model.name)
                  .take(2)
                  .join(' · '),
      ),
      note: TTag(
        profile.isReady
            ? 'provider_ready'.tr
            : profile.supportsImageGeneration
            ? 'provider_pending'.tr
            : 'provider_image_unsupported_short'.tr,
        icon: null,
        needCloseIcon: false,
        colorPreset: profile.isReady
            ? TTagColorPreset.success
            : TTagColorPreset.warning,
        variant: TTagVariant.light,
        size: TTagSize.small,
      ),
      prefix: ProviderBrandLogo(
        logoKey: preset?.logoKey ?? 'provider',
        label: name,
        size: 40,
      ),
      arrow: false,
      trailing: PoseWearGlyph(
        Assets.icons.chevronRight,
        color: context.tTheme.textColorPlaceholder,
      ),
      onTap: () => Get.toNamed(AppRoutes.providerEdit, arguments: profile.id),
    );
  }
}

String _providerName(ProviderProfile profile) =>
    ProviderCatalog.presetById(profile.providerId)?.displayName ??
    (profile.isCustom ? 'provider_custom'.tr : profile.name);
