import 'dart:async';
import 'dart:typed_data';

import 'package:extended_image/extended_image.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/image_generation_placeholder.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_image_viewer.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/gallery_controller.dart';
import '../domain/catalog_asset.dart';
import 'catalog_image_preview.dart';
import 'catalog_remote_image.dart';

class GalleryPage extends GetView<GalleryController> {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, topInset + 6, 16, 92 + bottomInset),
      child: Column(
        children: [
          _buildHeader(context),
          const SizedBox(height: 8),
          Expanded(child: _buildContent(context)),
        ],
      ),
    );
  });

  Widget _buildHeader(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        Expanded(
          child: Text(
            'gallery_title'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'my_favorites'.tr,
          child: TButton(
            size: TButtonSize.large,
            shape: TButtonShape.circle,
            variant: TButtonVariant.fill,
            colorPreset: TButtonColorPreset.light,
            icon: PoseWearGlyph(
              Assets.icons.bookmark,
              color: context.tTheme.brandColor,
            ),
            onPressed: () => Get.find<HomeController>().openMyDestination(
              MyDestination.favorites,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildContent(BuildContext context) {
    final result = controller.inspirationResult.value;
    final references = controller.inspirationReferences.toList();
    if (controller.isInspirationLoading.value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _InspirationLoadingContent(
              progress: controller.inspirationProgress.value,
              references: references,
            ),
          ),
          _LookActions(onTryOn: () {}, onRegenerate: () {}, disabled: true),
        ],
      );
    }
    if (controller.inspirationError.value.isNotEmpty) {
      return _ErrorState(
        message: controller.inspirationError.value,
        onRetry: controller.openInspiration,
      );
    }
    if (result == null && !controller.hasReadyInspirationProvider.value) {
      return _NoProviderState(
        hasConfiguredProvider:
            controller.hasConfiguredInspirationProviders.value,
        onConfigure: _openProviderSettings,
      );
    }
    if (result == null) {
      return _ErrorState(
        message: 'inspiration_empty'.tr,
        onRetry: controller.openInspiration,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: PageView.builder(
            key: ValueKey(controller.inspirationSetVersion.value),
            itemCount: controller.inspirationResults.length,
            onPageChanged: controller.showInspiration,
            itemBuilder: (context, index) => _GeneratedLookCard(
              key: ValueKey('inspiration-result-$index'),
              imageBytes: controller.inspirationResults[index].bytes,
              onTap: () => unawaited(
                PoseWearImageViewer.showMemory(
                  context,
                  images: [controller.inspirationResults[index].bytes],
                  labels: ['inspiration_complete_look'.tr],
                ),
              ),
            ),
          ),
        ),
        if (controller.inspirationResults.length > 1) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${controller.inspirationIndex.value + 1} / ${controller.inspirationResults.length}',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: context.tTheme.textColorSecondary),
            ),
          ),
        ],
        if (references.isNotEmpty) ...[
          const SizedBox(height: 10),
          _ReferenceSection(references: references),
          const SizedBox(height: 10),
        ] else
          const SizedBox(height: 12),
        _LookActions(
          onTryOn: controller.useInspirationInStudio,
          onRegenerate: controller.openInspiration,
        ),
      ],
    );
  }

  void _openProviderSettings() {
    Get.find<HomeController>().openMyDestination(MyDestination.settings);
  }
}

class _GeneratedLookCard extends StatelessWidget {
  const _GeneratedLookCard({
    required this.imageBytes,
    required this.onTap,
    super.key,
  });

  final Uint8List imageBytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    image: true,
    label: 'gallery_image_fullscreen'.tr,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExtendedImage.memory(
              imageBytes,
              fit: BoxFit.contain,
              cacheWidth:
                  (MediaQuery.sizeOf(context).width *
                          MediaQuery.devicePixelRatioOf(context))
                      .round(),
              filterQuality: FilterQuality.medium,
              loadStateChanged: (state) {
                if (state.extendedImageLoadState == LoadState.loading) {
                  return _DecodedImageSkeleton(
                    onReduceMotion: MotionTokens.shouldReduce(context),
                  );
                }
                if (state.extendedImageLoadState == LoadState.failed) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'gallery_image_error'.tr,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return null;
              },
            ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x33000000),
                      Colors.transparent,
                      Color(0x88000000),
                    ],
                    stops: [0, 0.38, 1],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 14,
              start: 14,
              child: IgnorePointer(
                child: _ImageBadge(label: 'inspiration_ai_badge'.tr),
              ),
            ),
            PositionedDirectional(
              start: 18,
              end: 18,
              bottom: 18,
              child: IgnorePointer(
                child: Text(
                  'inspiration_complete_look'.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    shadows: const [
                      Shadow(color: Color(0x77000000), blurRadius: 8),
                    ],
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

class _ImageBadge extends StatelessWidget {
  const _ImageBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.48),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PoseWearGlyph(Assets.icons.sparkle, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

class _ReferenceSection extends GetView<GalleryController> {
  const _ReferenceSection({required this.references, this.enabled = true});

  final List<CatalogAsset> references;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: context.tTheme.brandColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'inspiration_sources'.tr,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      if (references.isNotEmpty) ...[
        const SizedBox(height: 8),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: references.length,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (context, index) => _ReferenceCard(
              asset: references[index],
              onTap: enabled ? () => _openReference(references[index]) : null,
              onImageTap: enabled
                  ? () => unawaited(
                      openCatalogAssetPreview(
                        context,
                        controller,
                        references[index],
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    ],
  );

  void _openReference(CatalogAsset asset) {
    controller.recordViewed(asset);
    Get.toNamed<void>(AppRoutes.catalogDetail, arguments: asset.id);
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({
    required this.asset,
    required this.onTap,
    required this.onImageTap,
  });

  final CatalogAsset asset;
  final VoidCallback? onTap;
  final VoidCallback? onImageTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 174,
    child: Material(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            CatalogRemoteImage(
              url: asset.thumbnailUrl,
              width: 64,
              height: 82,
              fit: BoxFit.contain,
              loadingSize: 15,
              onTap: onImageTap,
              semanticLabel: 'gallery_image_fullscreen'.tr,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.categoryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: context.tTheme.textColorSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      asset.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LookActions extends StatelessWidget {
  const _LookActions({
    required this.onTryOn,
    required this.onRegenerate,
    this.disabled = false,
  });

  final VoidCallback onTryOn;
  final VoidCallback onRegenerate;
  final bool disabled;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        width: double.infinity,
        height: 50,
        child: TButton(
          size: TButtonSize.large,
          shape: TButtonShape.round,
          variant: TButtonVariant.fill,
          colorPreset: TButtonColorPreset.primary,
          icon: PoseWearGlyph(
            Assets.icons.garment,
            size: 19,
            color: Colors.white,
          ),
          onPressed: disabled ? null : onTryOn,
          child: Text('inspiration_try_on'.tr),
        ),
      ),
      const SizedBox(height: 7),
      SizedBox(
        width: double.infinity,
        height: 46,
        child: TButton(
          size: TButtonSize.large,
          shape: TButtonShape.round,
          variant: TButtonVariant.outline,
          colorPreset: TButtonColorPreset.defaultTheme,
          icon: PoseWearGlyph(
            Assets.icons.sparkle,
            size: 18,
            color: context.tTheme.brandColor,
          ),
          onPressed: disabled ? null : onRegenerate,
          child: Text('inspiration_regenerate'.tr),
        ),
      ),
    ],
  );
}

class _InspirationLoadingContent extends StatelessWidget {
  const _InspirationLoadingContent({
    required this.progress,
    required this.references,
  });

  final double progress;
  final List<CatalogAsset> references;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('inspiration-loading-content'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ImageGenerationPlaceholder(
          key: const ValueKey('gallery-generation-placeholder'),
          progress: progress,
          semanticsLabel: 'image_generation_progress'.tr,
          borderRadius: 24,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'inspiration_generating'.tr,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: context.tTheme.textColorSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 10),
      _ReferenceSection(references: references, enabled: false),
    ],
  );
}

class _DecodedImageSkeleton extends StatelessWidget {
  const _DecodedImageSkeleton({required this.onReduceMotion});

  final bool onReduceMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color:
            Theme.of(context).extension<TSkeletonThemeData>()?.blockColor ??
            context.tTheme.bgColorSecondaryContainer,
        child: TSkeleton.custom(
          delay: const Duration(milliseconds: 160),
          animation: onReduceMotion ? null : TSkeletonAnimation.gradient,
          layout: TSkeletonLayout(
            rows: [
              [
                TSkeletonBlock.rectangle(
                  width: double.infinity,
                  height: constraints.maxHeight,
                  style: const TSkeletonBlockStyle(borderRadius: 24),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _NoProviderState extends StatelessWidget {
  const _NoProviderState({
    required this.hasConfiguredProvider,
    required this.onConfigure,
  });

  final bool hasConfiguredProvider;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 216,
              height: 216,
              decoration: BoxDecoration(
                color: context.tTheme.bgColorSecondaryContainer,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(
                  color: context.tTheme.componentStroke.withValues(alpha: .72),
                ),
              ),
              alignment: Alignment.center,
              child: PoseWearArtwork(
                asset: Assets.icons.inspirationEmpty,
                size: 202,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              (hasConfiguredProvider
                      ? 'inspiration_provider_unavailable_title'
                      : 'inspiration_provider_missing_title')
                  .tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              (hasConfiguredProvider
                      ? 'inspiration_provider_unavailable_body'
                      : 'inspiration_provider_missing_body')
                  .tr,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.tTheme.textColorSecondary,
                height: 1.4,
              ),
            ),
            if (!hasConfiguredProvider) ...[
              const SizedBox(height: 18),
              TButton(
                size: TButtonSize.large,
                shape: TButtonShape.round,
                variant: TButtonVariant.fill,
                colorPreset: TButtonColorPreset.primary,
                onPressed: onConfigure,
                child: Text('inspiration_configure_provider'.tr),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PoseWearGlyph(
            Assets.icons.info,
            size: 34,
            color: context.tTheme.textColorPlaceholder,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          TButton(
            variant: TButtonVariant.outline,
            onPressed: onRetry,
            child: Text('gallery_retry'.tr),
          ),
        ],
      ),
    ),
  );
}
