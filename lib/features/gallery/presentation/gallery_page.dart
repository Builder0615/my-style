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
import '../../studio/domain/generation_types.dart';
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
    child: Text(
      'gallery_title'.tr,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
    ),
  );

  Widget _buildContent(BuildContext context) {
    final result = controller.inspirationResult.value;
    final lookResults = controller.inspirationResults.toList();
    final references = controller.inspirationReferences.toList();
    if (lookResults.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _InspirationCarousel(
              key: ValueKey(controller.inspirationSetVersion.value),
              controller: controller,
              results: lookResults,
              progresses: controller.inspirationProgresses.toList(),
              errors: controller.inspirationErrors.toList(),
            ),
          ),
          if (references.isNotEmpty) ...[
            const SizedBox(height: 22),
            _ReferenceSection(references: references),
            const SizedBox(height: 18),
          ] else
            const SizedBox(height: 18),
          _LookActions(
            onTryOn: controller.useInspirationInStudio,
            onRegenerate: controller.openInspiration,
            tryOnEnabled: result != null,
            regenerateEnabled: !controller.isInspirationLoading.value,
          ),
        ],
      );
    }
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
          _LookActions(
            onTryOn: () {},
            onRegenerate: () {},
            tryOnEnabled: false,
            regenerateEnabled: false,
          ),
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
    return _ErrorState(
      message: 'inspiration_empty'.tr,
      onRetry: controller.openInspiration,
    );
  }

  void _openProviderSettings() {
    Get.toNamed<void>(AppRoutes.settingsAi);
  }
}

class _InspirationCarousel extends StatefulWidget {
  const _InspirationCarousel({
    required this.controller,
    required this.results,
    required this.progresses,
    required this.errors,
    super.key,
  });

  final GalleryController controller;
  final List<GenerationResult?> results;
  final List<double> progresses;
  final List<String> errors;

  @override
  State<_InspirationCarousel> createState() => _InspirationCarouselState();
}

class _InspirationCarouselState extends State<_InspirationCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.controller.inspirationIndex.value,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.controller.inspirationIndex.value;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: widget.results.length,
          onPageChanged: widget.controller.showInspiration,
          itemBuilder: (context, index) {
            final image = widget.results[index];
            if (image != null) {
              return _GeneratedLookCard(
                key: ValueKey('inspiration-result-$index'),
                imageBytes: image.bytes,
                onTap: () => unawaited(
                  PoseWearImageViewer.showMemory(
                    context,
                    images: [image.bytes],
                    labels: ['inspiration_complete_look'.tr],
                  ),
                ),
              );
            }
            final error = widget.errors[index];
            if (error.isNotEmpty) {
              return _ErrorState(
                message: error,
                onRetry: widget.controller.openInspiration,
              );
            }
            return ImageGenerationPlaceholder(
              key: ValueKey('gallery-generation-placeholder-$index'),
              progress: widget.progresses[index],
              semanticsLabel: 'image_generation_progress'.tr,
              borderRadius: 24,
            );
          },
        ),
        if (widget.results.length > 1) ...[
          PositionedDirectional(
            start: 10,
            top: 0,
            bottom: 0,
            child: Center(
              child: _CarouselArrowButton(
                buttonKey: const ValueKey('inspiration-previous'),
                asset: Assets.icons.carouselPrevious,
                semanticLabel: 'inspiration_previous'.tr,
                enabled: currentIndex > 0,
                onPressed: _previous,
              ),
            ),
          ),
          PositionedDirectional(
            end: 10,
            top: 0,
            bottom: 0,
            child: Center(
              child: _CarouselArrowButton(
                buttonKey: const ValueKey('inspiration-next'),
                asset: Assets.icons.carouselNext,
                semanticLabel: 'inspiration_next'.tr,
                enabled: currentIndex < widget.results.length - 1,
                onPressed: _next,
              ),
            ),
          ),
        ],
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 12,
          child: IgnorePointer(
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Text(
                    '${currentIndex + 1} / ${widget.results.length}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: context.tTheme.textColorSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _previous() {
    final target = widget.controller.inspirationIndex.value - 1;
    if (target < 0) return;
    _moveTo(target);
  }

  void _next() {
    final target = widget.controller.inspirationIndex.value + 1;
    if (target >= widget.results.length) return;
    _moveTo(target);
  }

  void _moveTo(int page) {
    if (MotionTokens.shouldReduce(context)) {
      _pageController.jumpToPage(page);
      return;
    }
    unawaited(
      _pageController.animateToPage(
        page,
        duration: MotionTokens.routeEnterDuration,
        curve: MotionTokens.routeCurve,
      ),
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  const _CarouselArrowButton({
    required this.buttonKey,
    required this.asset,
    required this.semanticLabel,
    required this.enabled,
    required this.onPressed,
  });

  final Key buttonKey;
  final AssetGenImage asset;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: semanticLabel,
    child: SizedBox(
      width: 44,
      height: 44,
      child: TButton(
        key: buttonKey,
        size: TButtonSize.medium,
        variant: TButtonVariant.fill,
        shape: TButtonShape.circle,
        onPressed: enabled ? onPressed : null,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: const WidgetStatePropertyAll(Size.square(44)),
          fixedSize: const WidgetStatePropertyAll(Size.square(44)),
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: WidgetStatePropertyAll(
            Colors.black.withValues(alpha: enabled ? 0.38 : 0.18),
          ),
          overlayColor: WidgetStatePropertyAll(
            Colors.white.withValues(alpha: 0.12),
          ),
          shape: const WidgetStatePropertyAll(CircleBorder()),
        ),
        child: PoseWearGlyph(
          asset,
          size: 22,
          color: Colors.white.withValues(alpha: enabled ? 1 : 0.5),
        ),
      ),
    ),
  );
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
        child: ColoredBox(
          key: const ValueKey('inspiration-transparent-canvas'),
          color: Colors.transparent,
          child: ExtendedImage.memory(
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
        ),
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
              url: Get.find<GalleryController>().thumbnailUrlFor(asset),
              fallbackUrl: Get.find<GalleryController>().imageUrlFor(asset),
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
    required this.tryOnEnabled,
    required this.regenerateEnabled,
  });

  final VoidCallback onTryOn;
  final VoidCallback onRegenerate;
  final bool tryOnEnabled;
  final bool regenerateEnabled;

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
          onPressed: tryOnEnabled ? onTryOn : null,
          child: _LookActionLabel(
            asset: Assets.icons.inspirationTryOn,
            color: tryOnEnabled
                ? Colors.white
                : context.tTheme.textColorDisabled,
            label: 'inspiration_try_on'.tr,
          ),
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
          onPressed: regenerateEnabled ? onRegenerate : null,
          child: _LookActionLabel(
            asset: Assets.icons.inspirationRegenerate,
            color: regenerateEnabled
                ? context.tTheme.brandColor
                : context.tTheme.textColorDisabled,
            label: 'inspiration_regenerate'.tr,
          ),
        ),
      ),
    ],
  );
}

class _LookActionLabel extends StatelessWidget {
  const _LookActionLabel({
    required this.asset,
    required this.color,
    required this.label,
  });

  final AssetGenImage asset;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(
        width: 22,
        height: 22,
        child: Center(child: PoseWearGlyph(asset, size: 20, color: color)),
      ),
      const SizedBox(width: 8),
      Text(label),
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
      const SizedBox(height: 18),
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
