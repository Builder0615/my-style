import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../controllers/gallery_controller.dart';
import '../data/catalog_asset.dart';
import 'catalog_image_preview.dart';
import 'catalog_remote_image.dart';

class GalleryDetailPage extends StatefulWidget {
  const GalleryDetailPage({required this.assetId, super.key});

  final String assetId;

  @override
  State<GalleryDetailPage> createState() => _GalleryDetailPageState();
}

class _GalleryDetailPageState extends State<GalleryDetailPage> {
  late final GalleryController _controller;
  TSwiperController? _swiperController;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<GalleryController>();
    final asset = _controller.assetById(widget.assetId);
    if (asset != null && asset.angles.length > 1) {
      _swiperController = TSwiperController(
        initialIndex: _controller.selectedAngleIndexFor(asset),
      );
    }
  }

  @override
  void dispose() {
    _swiperController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asset = _controller.assetById(widget.assetId);
    if (asset == null) {
      return Scaffold(
        backgroundColor: context.tTheme.bgColorPage,
        appBar: PoseWearAppBar(title: null, onBack: () => Get.back<void>()),
        body: Center(child: Text('gallery_asset_missing'.tr)),
      );
    }

    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: () => Get.back<void>(),
        title: Text(
          _detailTitle(asset),
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                24 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                Obx(() => _buildCarousel(context, asset)),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        asset.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _FavoriteButton(asset: asset, controller: _controller),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TTag(
                      asset.categoryLabel,
                      icon: null,
                      needCloseIcon: false,
                      colorPreset: TTagColorPreset.primary,
                      variant: TTagVariant.light,
                    ),
                    for (final tag in asset.tags.take(3))
                      TTag(
                        tag,
                        icon: null,
                        needCloseIcon: false,
                        colorPreset: TTagColorPreset.success,
                        variant: TTagVariant.light,
                      ),
                    if (asset.isAdult)
                      TTag(
                        'gallery_adult'.tr,
                        icon: null,
                        needCloseIcon: false,
                        colorPreset: TTagColorPreset.warning,
                        variant: TTagVariant.light,
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                _SectionTitle(label: 'detail_prompt'.tr),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.tTheme.bgColorSecondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SelectableText(
                    asset.prompt,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                ),
                const SizedBox(height: 22),
                _SectionTitle(label: 'detail_source'.tr),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: context.tTheme.bgColorContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.tTheme.componentStroke),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      TCell(
                        title: Text('detail_author'.tr),
                        note: Text(asset.author),
                        arrow: false,
                      ),
                      TCell(
                        title: Text('detail_license'.tr),
                        note: Text(asset.license),
                        arrow: false,
                      ),
                      TCell(
                        title: Text('detail_attribution'.tr),
                        note: Text(asset.attribution),
                        arrow: false,
                      ),
                      TCell(
                        title: Text('detail_maturity'.tr),
                        note: Text(
                          asset.isAdult
                              ? 'detail_maturity_adult'.tr
                              : 'detail_maturity_general'.tr,
                        ),
                        arrow: false,
                      ),
                    ],
                  ),
                ),
                if (asset.category != GalleryCategory.portrait) ...[
                  const SizedBox(height: 10),
                  Text(
                    'detail_license_notice'.tr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.tTheme.textColorSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
                if (!asset.imageMayBeSentToProvider) ...[
                  const SizedBox(height: 8),
                  Text(
                    'gallery_text_only_notice'.tr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.tTheme.textColorSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              12 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: SizedBox(
              width: double.infinity,
              child: TButton(
                size: TButtonSize.large,
                colorPreset: TButtonColorPreset.primary,
                child: Text('detail_use'.tr),
                onPressed: () async {
                  final error = await _controller.useAssetInStudio(asset);
                  if (error != null) {
                    if (context.mounted) {
                      TToast.showText(error, context: context);
                    }
                    return;
                  }
                  await Get.offNamed<void>(AppRoutes.studio);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel(BuildContext context, CatalogAsset asset) {
    final hasAngles = asset.angles.length > 1;
    final itemCount = hasAngles ? asset.angles.length : 1;
    final selectedIndex = hasAngles
        ? _controller.selectedAngleIndexFor(asset)
        : 0;

    Widget page(int index) {
      final angle = hasAngles ? asset.angles[index] : null;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: CatalogRemoteImage(
          url: angle?.imageUrl ?? _controller.imageUrlFor(asset),
          fallbackUrl:
              angle?.thumbnailUrl ?? _controller.thumbnailUrlFor(asset),
          fit: BoxFit.contain,
          loadingSize: 28,
          semanticLabel: 'gallery_image_fullscreen'.tr,
          onTap: () => unawaited(
            openCatalogAssetPreview(
              context,
              _controller,
              asset,
              initialIndex: index,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.tTheme.bgColorSecondaryContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasAngles)
                    TSwiper(
                      controller: _swiperController,
                      itemCount: itemCount,
                      itemBuilder: (context, index) => page(index),
                      onChanged: (index) =>
                          _controller.selectAngle(asset.id, index),
                      pagination: TSwiperPaginationVariant.none,
                      physics: const PageScrollPhysics(),
                    )
                  else
                    page(0),
                  if (hasAngles) ...[
                    PositionedDirectional(
                      start: 12,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _CarouselArrow(
                          asset: Assets.icons.back,
                          semanticLabel: 'gallery_previous_image'.tr,
                          enabled: selectedIndex > 0,
                          onPressed: () => _moveCarousel(asset, -1),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: 12,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _CarouselArrow(
                          asset: Assets.icons.chevronRight,
                          semanticLabel: 'gallery_next_image'.tr,
                          enabled: selectedIndex < itemCount - 1,
                          onPressed: () => _moveCarousel(asset, 1),
                        ),
                      ),
                    ),
                  ],
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: Semantics(
                      button: true,
                      label: 'gallery_image_fullscreen'.tr,
                      child: TButton(
                        size: TButtonSize.medium,
                        shape: TButtonShape.circle,
                        variant: TButtonVariant.fill,
                        colorPreset: TButtonColorPreset.light,
                        icon: PoseWearGlyph(
                          Assets.icons.fullscreen,
                          size: 20,
                          color: context.tTheme.textColorPrimary,
                        ),
                        onPressed: () => unawaited(
                          openCatalogAssetPreview(
                            context,
                            _controller,
                            asset,
                            initialIndex: selectedIndex,
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 12,
                    bottom: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Text(
                          '${selectedIndex + 1}/$itemCount',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasAngles) ...[
          const SizedBox(height: 12),
          _buildAngleSelector(context, asset, selectedIndex),
        ],
      ],
    );
  }

  Widget _buildAngleSelector(
    BuildContext context,
    CatalogAsset asset,
    int selectedIndex,
  ) {
    Widget button(int index) => TButton(
      size: TButtonSize.large,
      shape: TButtonShape.round,
      variant: selectedIndex == index
          ? TButtonVariant.fill
          : TButtonVariant.outline,
      colorPreset: selectedIndex == index
          ? TButtonColorPreset.primary
          : TButtonColorPreset.defaultTheme,
      onPressed: () {
        _controller.selectAngle(asset.id, index);
        final swiper = _swiperController;
        if (swiper != null) unawaited(swiper.animateTo(index));
      },
      child: Text(
        asset.angles[index].title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    if (asset.angles.length <= 3) {
      return Row(
        children: [
          for (var index = 0; index < asset.angles.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            Expanded(child: button(index)),
          ],
        ],
      );
    }

    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var index = 0; index < asset.angles.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              SizedBox(width: 104, child: button(index)),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _moveCarousel(CatalogAsset asset, int delta) async {
    final current = _controller.selectedAngleIndexFor(asset);
    final next = (current + delta).clamp(0, asset.angles.length - 1).toInt();
    if (next == current) return;
    _controller.selectAngle(asset.id, next);
    await _swiperController?.animateTo(next);
  }

  String _detailTitle(CatalogAsset asset) => switch (asset.category) {
    GalleryCategory.outfit ||
    GalleryCategory.animated => 'detail_title_outfit'.tr,
    GalleryCategory.portrait => 'detail_title_portrait'.tr,
    _ => 'detail_title_pose'.tr,
  };
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.asset, required this.controller});

  final CatalogAsset asset;
  final GalleryController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final saved = controller.isFavorite(asset);
    return Semantics(
      button: true,
      selected: saved,
      label: saved ? 'gallery_remove_favorite'.tr : 'gallery_add_favorite'.tr,
      child: TButton(
        size: TButtonSize.large,
        shape: TButtonShape.rectangle,
        variant: TButtonVariant.fill,
        colorPreset: TButtonColorPreset.light,
        icon: PoseWearGlyph(
          saved ? Assets.icons.favoriteFilled : Assets.icons.favoriteEmpty,
          size: 24,
          color: saved
              ? context.tTheme.brandColor
              : context.tTheme.textColorPrimary,
        ),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(52, 52)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        onPressed: () => controller.toggleFavorite(asset),
      ),
    );
  });
}

class _CarouselArrow extends StatelessWidget {
  const _CarouselArrow({
    required this.asset,
    required this.semanticLabel,
    required this.enabled,
    required this.onPressed,
  });

  final AssetGenImage asset;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: semanticLabel,
    child: TButton(
      size: TButtonSize.medium,
      shape: TButtonShape.circle,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.light,
      icon: PoseWearGlyph(
        asset,
        size: 18,
        color: enabled
            ? context.tTheme.textColorPrimary
            : context.tTheme.textColorDisabled,
      ),
      onPressed: enabled ? onPressed : null,
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w600),
  );
}
