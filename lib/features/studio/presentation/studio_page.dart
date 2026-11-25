import 'dart:async';
import 'dart:math' as math;

import 'package:extended_image/extended_image.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/image_generation_placeholder.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_image_viewer.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../core/design_system/posewear_search_field.dart';
import '../../../core/design_system/provider_model_capability_tags.dart';
import '../../../data/providers/provider_catalog.dart';
import '../../../data/providers/provider_profile.dart';
import '../../gallery/controllers/gallery_controller.dart';
import '../../gallery/domain/catalog_asset.dart';
import '../../gallery/presentation/catalog_image_preview.dart';
import '../../gallery/presentation/catalog_remote_image.dart';
import '../../settings/presentation/provider_brand_logo.dart';
import '../controllers/studio_controller.dart';

enum _PhotoSource { upload, catalog }

class StudioPage extends GetView<StudioController> {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    backgroundColor: context.tTheme.bgColorContainer,
    appBar: _StudioPageAppBar(controller: controller),
    body: Material(
      color: context.tTheme.bgColorContainer,
      child: Obx(() {
        final viewPadding = MediaQuery.viewPaddingOf(context);
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final bottomPadding = keyboardInset > 0 ? 8.0 : viewPadding.bottom + 12;
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 2, 12, bottomPadding),
          child: Column(
            children: [
              SizedBox(
                height:
                    controller.currentStep.value == StudioController.summaryStep
                    ? 0
                    : 8,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: MotionTokens.shouldReduce(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.topCenter,
                    children: [...previousChildren, ?currentChild],
                  ),
                  child: controller.isGenerating.value
                      ? _GeneratingPreview(
                          key: const ValueKey('generating'),
                          progress: controller.generationProgress.value,
                        )
                      : controller.currentStep.value ==
                            StudioController.summaryStep
                      ? _SummaryStep(
                          key: const ValueKey('summary'),
                          controller: controller,
                          onChangePhoto: _showPhotoSourceActions,
                          onSelectModel: _showModelSelection,
                        )
                      : controller.currentStep.value ==
                            StudioController.descriptionStep
                      ? _DescriptionStep(
                          key: const ValueKey('description'),
                          controller: controller,
                        )
                      : _PhotoStep(
                          key: ValueKey(controller.currentStep.value),
                          controller: controller,
                          role: _roleForStep(controller.currentStep.value),
                          onUpload: () => controller.choosePhoto(
                            _roleForStep(controller.currentStep.value),
                          ),
                          onChooseFromLibrary: () => _chooseFromCatalog(
                            context,
                            _roleForStep(controller.currentStep.value),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              if (controller.isGenerating.value)
                _buildGeneratingButton(context)
              else if (controller.currentStep.value ==
                  StudioController.summaryStep)
                _buildGenerateButton(context)
              else
                _buildContinueActions(context),
            ],
          ),
        );
      }),
    ),
  );

  Widget _buildContinueActions(BuildContext context) {
    final step = controller.currentStep.value;
    if (step < StudioController.descriptionStep) {
      final role = _roleForStep(step);
      final isPerson = role == PhotoRole.person;
      final canContinue = !isPerson || controller.photoFor(role) != null;
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: TButton(
              size: TButtonSize.large,
              variant: TButtonVariant.fill,
              colorPreset: TButtonColorPreset.primary,
              shape: TButtonShape.round,
              onPressed: canContinue ? controller.nextStep : null,
              child: Text('studio_step_next'.tr),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            isPerson
                ? 'studio_person_required_note'.tr
                : 'studio_reference_optional_note'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.tTheme.textColorSecondary),
          ),
        ],
      );
    }
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: TButton(
            size: TButtonSize.large,
            variant: TButtonVariant.fill,
            colorPreset: TButtonColorPreset.primary,
            shape: TButtonShape.round,
            onPressed: controller.nextStep,
            child: Text('studio_review'.tr),
          ),
        ),
        TButton(
          size: TButtonSize.small,
          variant: TButtonVariant.text,
          onPressed: controller.nextStep,
          child: Text('studio_skip_description'.tr),
        ),
      ],
    );
  }

  Widget _buildGenerateButton(BuildContext context) => SizedBox(
    width: double.infinity,
    child: TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.primary,
      shape: TButtonShape.round,
      onPressed: () async {
        final error = await controller.generate();
        if (!context.mounted) return;
        if (error != null) {
          TToast.showText(error, context: context);
        } else {
          await Get.toNamed<void>(AppRoutes.studioResult);
        }
      },
      child: Text('studio_generate'.tr),
    ),
  );

  Widget _buildGeneratingButton(BuildContext context) => SizedBox(
    width: double.infinity,
    child: TButton(
      key: const ValueKey('studio-generating-button'),
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.primary,
      shape: TButtonShape.round,
      onPressed: null,
      child: Text('studio_generating'.tr),
    ),
  );

  Future<void> _chooseFromCatalog(BuildContext context, PhotoRole role) async {
    final gallery = Get.find<GalleryController>();
    gallery.clearStudioCatalogSearch();
    await gallery.ensureCatalogLoaded();
    if (!context.mounted) return;
    final available = _assetsForRole(gallery, role);
    if (available.isEmpty) {
      TToast.showText('studio_library_empty'.tr, context: context);
      return;
    }
    final textOnlyReference = await Get.bottomSheet<bool>(
      _CatalogPhotoPicker(role: role),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      ignoreSafeArea: false,
    );
    if (textOnlyReference == true && context.mounted) {
      TToast.showText('studio_text_reference_added'.tr, context: context);
    }
  }

  List<CatalogAsset> _assetsForRole(GalleryController gallery, PhotoRole role) {
    final categories = switch (role) {
      PhotoRole.person => {GalleryCategory.portrait},
      PhotoRole.outfit => {GalleryCategory.outfit, GalleryCategory.animated},
      PhotoRole.pose => {GalleryCategory.pose, GalleryCategory.deepPose},
    };
    return gallery.assets
        .where(
          (asset) =>
              categories.contains(asset.category) &&
              (gallery.showAdultContent.value || !asset.isAdult),
        )
        .toList(growable: false);
  }

  void _showPhotoSourceActions(BuildContext context, PhotoRole role) {
    _PhotoSource? sourceToOpen;
    TActionSheet.showList<_PhotoSource>(
      context,
      align: TActionSheetAlign.left,
      subtitle: 'studio_change_photo_hint'.tr,
      cancelText: 'common_cancel'.tr,
      items: [
        TActionSheetItem(
          value: _PhotoSource.upload,
          label: 'studio_upload_photo'.tr,
          icon: PoseWearGlyph(
            Assets.icons.addPhoto,
            color: context.tTheme.brandColor,
          ),
        ),
        TActionSheetItem(
          value: _PhotoSource.catalog,
          label: 'studio_choose_library'.tr,
          icon: PoseWearGlyph(
            Assets.icons.gallery,
            color: context.tTheme.brandColor,
          ),
        ),
      ],
      onSelected: (item) => sourceToOpen = item.value,
      onClosed: () {
        if (sourceToOpen == null) return;
        if (sourceToOpen == _PhotoSource.upload) {
          unawaited(controller.choosePhoto(role));
        } else {
          unawaited(_chooseFromCatalog(context, role));
        }
      },
    );
  }

  void _showModelSelection(BuildContext context) {
    unawaited(_presentModelSelection(context));
  }

  Future<void> _presentModelSelection(BuildContext context) async {
    await controller.ensureModelSelection();
    if (!context.mounted) return;
    final models = controller.availableModels;
    final configuredModels = controller.configuredModels;
    if (configuredModels.isEmpty) {
      await Get.toNamed<void>(AppRoutes.providerSelect);
      return;
    }
    final lastUsedId = controller.lastSelectedModelProfileId.value;
    TPopup.show(
      context,
      options: TPopupOptions.bottom(
        height: MediaQuery.sizeOf(context).height * 0.72,
        radius: 24,
        backgroundColor: context.tTheme.bgColorContainer,
        useSafeArea: false,
        overlay: const TPopupOverlayConfig(
          showOverlay: true,
          closeOnClick: true,
        ),
        child: _ModelProfilePickerPanel(
          profiles: configuredModels,
          selectedProfileId: controller.selectedProfileId.value ?? '',
          subtitle:
              (models.isEmpty
                      ? 'studio_model_no_image_provider_hint'
                      : 'studio_model_picker_hint')
                  .tr,
          nameOf: _providerName,
          statusOf: (profile) => _modelStatus(profile, lastUsedId: lastUsedId),
          logoKeyOf: (profile) =>
              ProviderCatalog.presetById(profile.providerId)?.logoKey ??
              'provider',
          onSelected: (profile) {
            unawaited(controller.selectProvider(profile.id));
          },
          onAddProvider: () {
            unawaited(Get.toNamed<void>(AppRoutes.providerSelect));
          },
        ),
      ),
    );
  }

  String _modelStatus(ProviderProfile profile, {required String? lastUsedId}) {
    if (!profile.supportsImageGeneration) {
      return profile.providerId == 'opencode-go'
          ? 'studio_model_opencode_go_text_only'.tr
          : 'studio_model_unsupported'.tr;
    }
    if (!profile.hasRequiredConfiguration) {
      return 'studio_model_incomplete'.tr;
    }
    return [
      profile.model,
      if (profile.id == lastUsedId) 'studio_last_used'.tr,
    ].join(' · ');
  }

  String _providerName(ProviderProfile profile) =>
      ProviderCatalog.presetById(profile.providerId)?.displayName ??
      (profile.isCustom ? 'provider_custom'.tr : profile.name);
}

class _ModelProfilePickerPanel extends StatelessWidget {
  const _ModelProfilePickerPanel({
    required this.profiles,
    required this.selectedProfileId,
    required this.subtitle,
    required this.nameOf,
    required this.statusOf,
    required this.logoKeyOf,
    required this.onSelected,
    required this.onAddProvider,
  });

  final List<ProviderProfile> profiles;
  final String selectedProfileId;
  final String subtitle;
  final String Function(ProviderProfile profile) nameOf;
  final String Function(ProviderProfile profile) statusOf;
  final String Function(ProviderProfile profile) logoKeyOf;
  final ValueChanged<ProviderProfile> onSelected;
  final VoidCallback onAddProvider;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'studio_model_picker_title'.tr,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.tTheme.textColorSecondary),
                    ),
                  ],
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
          const SizedBox(height: 10),
          const TDivider(),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.separated(
              itemCount: profiles.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                if (index == profiles.length) {
                  return TButton(
                    key: const ValueKey('studio-add-model-provider'),
                    size: TButtonSize.large,
                    variant: TButtonVariant.outline,
                    onPressed: () {
                      Navigator.maybePop(context);
                      onAddProvider();
                    },
                    style: ButtonStyle(
                      minimumSize: const WidgetStatePropertyAll(
                        Size.fromHeight(58),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        PoseWearGlyph(
                          Assets.icons.add,
                          size: 20,
                          color: context.tTheme.brandColor,
                        ),
                        const SizedBox(width: 8),
                        Text('studio_add_generation_provider'.tr),
                      ],
                    ),
                  );
                }
                final profile = profiles[index];
                final enabled = profile.isReady;
                final selected = profile.id == selectedProfileId;
                return Opacity(
                  opacity: enabled ? 1 : 0.5,
                  child: TButton(
                    key: ValueKey('studio-model-profile-${profile.id}'),
                    size: TButtonSize.large,
                    variant: TButtonVariant.text,
                    onPressed: enabled
                        ? () {
                            Navigator.maybePop(context);
                            onSelected(profile);
                          }
                        : null,
                    style: ButtonStyle(
                      alignment: Alignment.centerLeft,
                      minimumSize: const WidgetStatePropertyAll(
                        Size.fromHeight(82),
                      ),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: selected
                                ? context.tTheme.brandColor
                                : context.tTheme.componentStroke,
                          ),
                        ),
                      ),
                      backgroundColor: WidgetStatePropertyAll(
                        selected
                            ? context.tTheme.brandColorLight.withValues(
                                alpha: 0.45,
                              )
                            : context.tTheme.bgColorSecondaryContainer
                                  .withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        ProviderBrandLogo(
                          logoKey: logoKeyOf(profile),
                          label: nameOf(profile),
                          size: 40,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      nameOf(profile),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: enabled
                                                ? context
                                                      .tTheme
                                                      .textColorPrimary
                                                : context
                                                      .tTheme
                                                      .textColorDisabled,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ProviderModelCapabilityTags(
                                    capabilities:
                                        profile.effectiveModelCapabilities,
                                    enabled: enabled,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                statusOf(profile),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: context.tTheme.textColorSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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

class _StudioPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _StudioPageAppBar({required this.controller});

  final StudioController controller;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => Obx(() {
    final step = controller.currentStep.value;
    return PoseWearAppBar(
      onBack: controller.previousStep,
      title: Text(
        (step == StudioController.summaryStep
                ? 'studio_confirm_title'
                : 'studio_title')
            .tr,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      actions: [
        SizedBox(
          width: 88,
          child: Align(
            alignment: Alignment.center,
            child: _buildAction(context, step),
          ),
        ),
      ],
    );
  });

  Widget _buildAction(BuildContext context, int step) {
    if (step == StudioController.summaryStep) {
      return PoseWearIconButton(
        key: const ValueKey('studio-restart-button'),
        asset: Assets.icons.restart,
        semanticLabel: 'studio_restart_steps'.tr,
        onPressed: () => controller.goToStep(0),
        color: context.tTheme.brandColor,
        iconSize: 28,
      );
    }
    if (step == 0) {
      return Text(
        '1 / 4',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: context.tTheme.brandColor,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    return TButton(
      size: TButtonSize.small,
      variant: TButtonVariant.text,
      onPressed: () => controller.goToStep(step + 1),
      child: Text('studio_skip'.tr),
    );
  }
}

PhotoRole _roleForStep(int step) => switch (step) {
  0 => PhotoRole.person,
  1 => PhotoRole.outfit,
  _ => PhotoRole.pose,
};

String _stepLabel(int step) => switch (step) {
  0 => 'studio_step_person'.tr,
  1 => 'studio_step_outfit'.tr,
  2 => 'studio_step_pose'.tr,
  3 => 'studio_step_description'.tr,
  _ => 'studio_step_summary'.tr,
};

class _PhotoStep extends StatelessWidget {
  const _PhotoStep({
    required this.controller,
    required this.role,
    required this.onUpload,
    required this.onChooseFromLibrary,
    super.key,
  });

  final StudioController controller;
  final PhotoRole role;
  final VoidCallback onUpload;
  final VoidCallback onChooseFromLibrary;

  int get _step => switch (role) {
    PhotoRole.person => 0,
    PhotoRole.outfit => 1,
    PhotoRole.pose => 2,
  };

  String get _title => switch (role) {
    PhotoRole.person => 'studio_person_step_title'.tr,
    PhotoRole.outfit => 'studio_outfit_step_title'.tr,
    PhotoRole.pose => 'studio_pose_step_title'.tr,
  };

  String get _help => switch (role) {
    PhotoRole.person => 'studio_person_step_help'.tr,
    PhotoRole.outfit => 'studio_outfit_step_help'.tr,
    PhotoRole.pose => 'studio_pose_step_help'.tr,
  };

  String get _libraryLabel => switch (role) {
    PhotoRole.person => 'studio_person_library'.tr,
    PhotoRole.outfit => 'studio_outfit_library'.tr,
    PhotoRole.pose => 'studio_pose_library'.tr,
  };

  String get _uploadLabel => switch (role) {
    PhotoRole.person => 'studio_person_upload'.tr,
    PhotoRole.outfit => 'studio_outfit_upload'.tr,
    PhotoRole.pose => 'studio_pose_upload'.tr,
  };

  AssetGenImage get _libraryIcon => switch (role) {
    PhotoRole.person => Assets.icons.portrait,
    PhotoRole.outfit => Assets.icons.garment,
    PhotoRole.pose => Assets.icons.gallery,
  };

  @override
  Widget build(BuildContext context) => Obx(() {
    final photo = controller.photoFor(role);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepProgress(currentStep: _step),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                Text(
                  _title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  _help,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: context.tTheme.textColorSecondary),
                ),
                const SizedBox(height: 12),
                AspectRatio(
                  aspectRatio: 1.55,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (photo != null)
                          Semantics(
                            button: true,
                            image: true,
                            label: 'gallery_image_fullscreen'.tr,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => unawaited(
                                PoseWearImageViewer.showMemory(
                                  context,
                                  images: [photo.bytes],
                                  labels: [_title],
                                ),
                              ),
                              child: ExtendedImage.memory(
                                photo.bytes,
                                fit: BoxFit.contain,
                                clearMemoryCacheWhenDispose: true,
                              ),
                            ),
                          )
                        else
                          const _StudioPhotoPlaceholder(),
                        if (photo != null)
                          PositionedDirectional(
                            top: 8,
                            end: 8,
                            child: TButton(
                              size: TButtonSize.medium,
                              shape: TButtonShape.circle,
                              variant: TButtonVariant.fill,
                              colorPreset: TButtonColorPreset.light,
                              icon: PoseWearGlyph(
                                Assets.icons.close,
                                color: context.tTheme.textColorPrimary,
                              ),
                              onPressed: () => controller.removePhoto(role),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _PhotoSelectionAction(
                  icon: Assets.icons.addPhoto,
                  title: _uploadLabel,
                  onPressed: onUpload,
                ),
                const SizedBox(height: 9),
                _PhotoSelectionAction(
                  icon: _libraryIcon,
                  title: _libraryLabel,
                  onPressed: onChooseFromLibrary,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ],
    );
  });
}

class _StudioPhotoPlaceholder extends StatelessWidget {
  const _StudioPhotoPlaceholder({this.iconSize = 76});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final pixelSize = (iconSize * MediaQuery.devicePixelRatioOf(context))
        .round();
    return ColoredBox(
      color: context.tTheme.bgColorSecondaryContainer,
      child: Center(
        child: Semantics(
          label: 'studio_photo_not_selected'.tr,
          image: true,
          child: ExtendedImage.asset(
            Assets.icons.questionPlaceholder.path,
            width: iconSize,
            height: iconSize,
            cacheWidth: pixelSize,
            cacheHeight: pixelSize,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

class _PhotoSelectionAction extends StatelessWidget {
  const _PhotoSelectionAction({
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  final AssetGenImage icon;
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.brandColorLight.withValues(alpha: 0.46),
    borderRadius: BorderRadius.circular(18),
    child: TCell(
      title: Text(title),
      prefix: PoseWearGlyph(icon, size: 26, color: context.tTheme.brandColor),
      arrow: false,
      trailing: PoseWearGlyph(
        Assets.icons.chevronRight,
        color: context.tTheme.textColorSecondary,
      ),
      onTap: onPressed,
    ),
  );
}

class _DescriptionStep extends StatelessWidget {
  const _DescriptionStep({required this.controller, super.key});

  final StudioController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _StepProgress(currentStep: StudioController.descriptionStep),
      const SizedBox(height: 18),
      Text(
        'studio_description_title'.tr,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      Text(
        'studio_description_optional'.tr,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.tTheme.textColorSecondary),
      ),
      const SizedBox(height: 18),
      TInput(
        controller: controller.promptController,
        focusNode: controller.promptFocusNode,
        clearButtonMode: TInputClearButtonMode.never,
        maxLines: 7,
        minLines: 5,
        inputType: TextInputType.multiline,
        hintText: 'studio_prompt_hint'.tr,
        inputAction: TextInputAction.newline,
      ),
      const Spacer(),
      Row(
        children: [
          PoseWearGlyph(
            Assets.icons.info,
            size: 18,
            color: context.tTheme.brandColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'studio_description_optional'.tr,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.tTheme.textColorSecondary),
            ),
          ),
        ],
      ),
    ],
  );
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final activeStep = currentStep
        .clamp(0, StudioController.descriptionStep)
        .toInt();
    final reduceMotion = MotionTokens.shouldReduce(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final stepCount = StudioController.descriptionStep + 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            '${activeStep + 1} / $stepCount',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: context.tTheme.textColorSecondary),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < stepCount; index++)
              Expanded(
                child: Semantics(
                  selected: index == activeStep,
                  label: '${index + 1} / $stepCount ${_stepLabel(index)}',
                  child: Column(
                    children: [
                      SizedBox(
                        height: 18,
                        child: Row(
                          children: [
                            Expanded(
                              child: index == 0
                                  ? const SizedBox.shrink()
                                  : _stepConnector(
                                      context,
                                      color: index <= activeStep
                                          ? context.tTheme.brandColor
                                          : context.tTheme.componentStroke,
                                    ),
                            ),
                            AnimatedContainer(
                              duration: duration,
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: index < activeStep
                                    ? context.tTheme.brandColor
                                    : context.tTheme.bgColorContainer,
                                border: Border.all(
                                  color: index <= activeStep
                                      ? context.tTheme.brandColor
                                      : context.tTheme.componentStroke,
                                  width: index == activeStep ? 2 : 1.5,
                                ),
                              ),
                            ),
                            Expanded(
                              child: index == stepCount - 1
                                  ? const SizedBox.shrink()
                                  : _stepConnector(
                                      context,
                                      color: index < activeStep
                                          ? context.tTheme.brandColor
                                          : context.tTheme.componentStroke,
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      AnimatedContainer(
                        duration: duration,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: index == activeStep
                              ? context.tTheme.brandColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          _stepLabel(index),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: index == activeStep
                                    ? context.tTheme.textColorAnti
                                    : index < activeStep
                                    ? context.tTheme.textColorPrimary
                                    : context.tTheme.textColorPlaceholder,
                                fontWeight: index == activeStep
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _stepConnector(BuildContext context, {required Color color}) =>
      AnimatedContainer(
        duration: MotionTokens.shouldReduce(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        height: 1.5,
        color: color,
      );
}

class _SummaryStep extends StatelessWidget {
  const _SummaryStep({
    required this.controller,
    required this.onChangePhoto,
    required this.onSelectModel,
    super.key,
  });

  final StudioController controller;
  final void Function(BuildContext context, PhotoRole role) onChangePhoto;
  final void Function(BuildContext context) onSelectModel;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'studio_selected_materials'.tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 9),
        SizedBox(
          height: 154,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final role = _roleForStep(index);
              return _SummaryPhotoCard(
                controller: controller,
                role: role,
                onTap: () => onChangePhoto(context, role),
              );
            },
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'studio_change_material_hint'.tr,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.tTheme.textColorSecondary),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                'studio_prompt'.tr,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TButton(
              size: TButtonSize.small,
              variant: TButtonVariant.text,
              onPressed: controller.promptFocusNode.requestFocus,
              child: Text('studio_edit_prompt'.tr),
            ),
          ],
        ),
        const SizedBox(height: 7),
        TInput(
          controller: controller.promptController,
          focusNode: controller.promptFocusNode,
          clearButtonMode: TInputClearButtonMode.never,
          maxLines: 3,
          minLines: 2,
          inputType: TextInputType.multiline,
          hintText: 'studio_prompt_hint'.tr,
          inputAction: TextInputAction.newline,
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Text(
              'studio_model'.tr,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ModelPickerTile(
                controller: controller,
                onTap: () => onSelectModel(context),
              ),
            ),
          ],
        ),
        Obx(() {
          if (controller.availableModels.isNotEmpty) {
            return const SizedBox.shrink();
          }
          final hasConfiguredBinding = controller.configuredModels.isNotEmpty;
          return Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text(
              (hasConfiguredBinding
                      ? 'studio_model_no_image_provider_note'
                      : 'studio_model_configure_note')
                  .tr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: hasConfiguredBinding
                    ? context.tTheme.warningColor
                    : context.tTheme.textColorSecondary,
                height: 1.4,
              ),
            ),
          );
        }),
        const SizedBox(height: 7),
        Text(
          'studio_privacy'.tr,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.tTheme.textColorSecondary),
        ),
      ],
    ),
  );
}

class _SummaryPhotoCard extends StatelessWidget {
  const _SummaryPhotoCard({
    required this.controller,
    required this.role,
    required this.onTap,
  });

  final StudioController controller;
  final PhotoRole role;
  final VoidCallback onTap;

  String get _label => switch (role) {
    PhotoRole.person => 'studio_step_person'.tr,
    PhotoRole.outfit => 'studio_step_outfit'.tr,
    PhotoRole.pose => 'studio_step_pose'.tr,
  };

  @override
  Widget build(BuildContext context) => Obx(() {
    final photo = controller.photoFor(role);
    final status = photo == null
        ? 'studio_not_selected'.tr
        : 'studio_photo_selected'.tr;
    return Semantics(
      button: true,
      label: '$_label, $status',
      child: SizedBox(
        width: 118,
        child: Material(
          color: context.tTheme.bgColorSecondaryContainer,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: photo == null
                      ? const _StudioPhotoPlaceholder(iconSize: 48)
                      : Semantics(
                          button: true,
                          image: true,
                          label: 'gallery_image_fullscreen'.tr,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => unawaited(
                              PoseWearImageViewer.showMemory(
                                context,
                                images: [photo.bytes],
                                labels: [_label],
                              ),
                            ),
                            child: ExtendedImage.memory(
                              photo.bytes,
                              fit: BoxFit.contain,
                              clearMemoryCacheWhenDispose: true,
                            ),
                          ),
                        ),
                ),
                ColoredBox(
                  color: context.tTheme.brandColorLight.withValues(alpha: 0.6),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 5, 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                status,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: context.tTheme.textColorSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        PoseWearGlyph(
                          Assets.icons.chevronRight,
                          size: 16,
                          color: context.tTheme.brandColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  });
}

class _ModelPickerTile extends StatelessWidget {
  const _ModelPickerTile({required this.controller, required this.onTap});

  final StudioController controller;
  final VoidCallback onTap;

  String _providerName(ProviderProfile profile) =>
      ProviderCatalog.presetById(profile.providerId)?.displayName ??
      (profile.isCustom ? 'provider_custom'.tr : profile.name);

  @override
  Widget build(BuildContext context) => Obx(() {
    final selected = controller.selectedProfile;
    final lastUsed =
        selected != null &&
        selected.id == controller.lastSelectedModelProfileId.value;
    final preset = selected == null
        ? null
        : ProviderCatalog.presetById(selected.providerId);
    return Semantics(
      button: true,
      label: selected == null
          ? 'studio_model_select'.tr
          : '${'studio_model'.tr}, ${_providerName(selected)}, ${selected.model}',
      child: Material(
        color: context.tTheme.brandColorLight,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                if (selected != null)
                  ProviderBrandLogo(
                    logoKey: preset?.logoKey ?? 'provider',
                    label: _providerName(selected),
                    size: 34,
                  )
                else
                  PoseWearGlyph(
                    Assets.icons.provider,
                    color: context.tTheme.brandColor,
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selected == null
                        ? 'studio_model_select'.tr
                        : '${_providerName(selected)} · ${selected.model}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selected == null
                          ? context.tTheme.textColorSecondary
                          : context.tTheme.textColorPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (lastUsed) ...[
                  const SizedBox(width: 5),
                  TTag(
                    'studio_last_used'.tr,
                    icon: null,
                    variant: TTagVariant.light,
                    size: TTagSize.small,
                    needCloseIcon: false,
                  ),
                ],
                const SizedBox(width: 4),
                PoseWearGlyph(
                  Assets.icons.chevronRight,
                  size: 17,
                  color: context.tTheme.textColorSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  });
}

class _GeneratingPreview extends StatelessWidget {
  const _GeneratingPreview({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.min(
        math.min(constraints.maxWidth, constraints.maxHeight),
        480.0,
      );
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: ImageGenerationPlaceholder(
            key: const ValueKey('studio-generation-placeholder'),
            progress: progress,
            semanticsLabel: 'image_generation_progress'.tr,
            borderRadius: 24,
          ),
        ),
      );
    },
  );
}

class _CatalogPhotoPicker extends StatefulWidget {
  const _CatalogPhotoPicker({required this.role});

  final PhotoRole role;

  @override
  State<_CatalogPhotoPicker> createState() => _CatalogPhotoPickerState();
}

class _CatalogPhotoPickerState extends State<_CatalogPhotoPicker> {
  final _focusNode = FocusNode();
  final _controller = Get.find<GalleryController>();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final preferredHeight = MediaQuery.sizeOf(context).height * 0.82;
        final sheetHeight = preferredHeight
            .clamp(0.0, constraints.maxHeight)
            .toDouble();
        return Material(
          color: context.tTheme.bgColorContainer,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: sheetHeight,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.tTheme.componentStroke,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _stepLabel(_roleStep(widget.role)),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      PoseWearIconButton(
                        asset: Assets.icons.close,
                        semanticLabel: 'common_cancel'.tr,
                        onPressed: () => Get.back<void>(),
                        color: context.tTheme.textColorSecondary,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: PoseWearSearchField(
                    controller: _controller.studioCatalogSearchController,
                    focusNode: _focusNode,
                    heroTag: 'studio-catalog-search-field',
                    heroEnabled: false,
                    hintText: 'studio_library_search'.tr,
                    suffix: Obx(
                      () => _controller.studioCatalogSearchText.value.isEmpty
                          ? const SizedBox.shrink()
                          : PoseWearIconButton(
                              asset: Assets.icons.close,
                              semanticLabel: 'search_clear'.tr,
                              onPressed: _controller.clearStudioCatalogSearch,
                              color: context.tTheme.textColorSecondary,
                            ),
                    ),
                    onChanged: _controller.updateStudioCatalogSearch,
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    final assets = _controller.assets
                        .where(
                          (asset) =>
                              _matchesRole(asset, widget.role) &&
                              _controller.matchesStudioCatalogSearch(asset) &&
                              (_controller.showAdultContent.value ||
                                  !asset.isAdult),
                        )
                        .toList(growable: false);
                    if (assets.isEmpty) {
                      return Center(child: Text('studio_library_empty'.tr));
                    }
                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 20 + bottom),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.7,
                          ),
                      itemCount: assets.length,
                      itemBuilder: (context, index) {
                        final asset = assets[index];
                        return Material(
                          color: context.tTheme.bgColorSecondaryContainer,
                          borderRadius: BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () async {
                              final error = await _controller.useAssetInStudio(
                                asset,
                              );
                              if (!context.mounted) return;
                              if (error != null) {
                                TToast.showText(error, context: context);
                                return;
                              }
                              Get.back(result: !asset.imageMayBeSentToProvider);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: CatalogRemoteImage(
                                    url: asset.thumbnailUrl,
                                    fallbackUrl: asset.imageUrl,
                                    fit: BoxFit.contain,
                                    semanticLabel:
                                        'gallery_image_fullscreen'.tr,
                                    onTap: () => unawaited(
                                      openCatalogAssetPreview(
                                        context,
                                        _controller,
                                        asset,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          asset.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      if (!asset.imageMayBeSentToProvider) ...[
                                        const SizedBox(width: 5),
                                        TTag(
                                          'gallery_text_only_badge'.tr,
                                          icon: null,
                                          size: TTagSize.small,
                                          variant: TTagVariant.light,
                                          needCloseIcon: false,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static bool _matchesRole(CatalogAsset asset, PhotoRole role) =>
      switch (role) {
        PhotoRole.person => asset.category == GalleryCategory.portrait,
        PhotoRole.outfit =>
          asset.category == GalleryCategory.outfit ||
              asset.category == GalleryCategory.animated,
        PhotoRole.pose =>
          asset.category == GalleryCategory.pose ||
              asset.category == GalleryCategory.deepPose,
      };

  static int _roleStep(PhotoRole role) => switch (role) {
    PhotoRole.person => 0,
    PhotoRole.outfit => 1,
    PhotoRole.pose => 2,
  };
}
