import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_icons.dart';
import '../controllers/gallery_controller.dart';
import '../data/catalog_asset.dart';
import 'catalog_remote_image.dart';

class CatalogAssetCard extends GetView<GalleryController> {
  const CatalogAssetCard({
    required this.asset,
    required this.onTap,
    this.onImageTap,
    this.showFavorite = false,
    this.showCategoryTag = false,
    super.key,
  });

  final CatalogAsset asset;
  final VoidCallback onTap;
  final VoidCallback? onImageTap;
  final bool showFavorite;
  final bool showCategoryTag;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.bgColorContainer,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (asset.angles.isEmpty)
                  CatalogRemoteImage(
                    url: asset.thumbnailUrl,
                    fallbackUrl: asset.imageUrl,
                    fit: BoxFit.contain,
                    onTap: onImageTap,
                    semanticLabel: 'gallery_image_fullscreen'.tr,
                  )
                else
                  Obx(
                    () => CatalogRemoteImage(
                      url: controller.thumbnailUrlFor(asset),
                      fallbackUrl: controller.imageUrlFor(asset),
                      fit: BoxFit.contain,
                      onTap: onImageTap,
                      semanticLabel: 'gallery_image_fullscreen'.tr,
                    ),
                  ),
                if (showCategoryTag)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: TTag(
                      asset.categoryLabel,
                      icon: null,
                      variant: TTagVariant.light,
                      size: TTagSize.small,
                      needCloseIcon: false,
                    ),
                  ),
                if (showFavorite)
                  Positioned(
                    right: 7,
                    top: 7,
                    child: Obx(() {
                      final saved = controller.isFavorite(asset);
                      return Semantics(
                        button: true,
                        selected: saved,
                        label: saved
                            ? 'gallery_remove_favorite'.tr
                            : 'gallery_add_favorite'.tr,
                        child: TButton(
                          size: TButtonSize.small,
                          shape: TButtonShape.circle,
                          variant: TButtonVariant.fill,
                          colorPreset: TButtonColorPreset.light,
                          icon: PoseWearGlyph(
                            saved
                                ? Assets.icons.favoriteFilled
                                : Assets.icons.favoriteEmpty,
                            size: 16,
                            color: saved
                                ? context.tTheme.brandColor
                                : context.tTheme.textColorPrimary,
                          ),
                          onPressed: () => controller.toggleFavorite(asset),
                        ),
                      );
                    }),
                  ),
              ],
            ),
          ),
          if (asset.angles.length > 1) _AngleThumbnails(asset: asset),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  asset.categoryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.tTheme.textColorSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _AngleThumbnails extends GetView<GalleryController> {
  const _AngleThumbnails({required this.asset});

  final CatalogAsset asset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const horizontalPadding = 9.0;
      const separator = 6.0;
      const minimumWidth = 36.0;
      final availableWidth = constraints.maxWidth - horizontalPadding * 2;
      final contentWidth =
          asset.angles.length * minimumWidth +
          (asset.angles.length - 1) * separator;
      final needsHorizontalScroll = contentWidth > availableWidth;

      Widget thumbnail(int index, {required bool expand}) => Obx(() {
        final selected = controller.selectedAngleIndexFor(asset) == index;
        final image = AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 34,
          width: expand ? null : minimumWidth,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? context.tTheme.brandColor
                  : context.tTheme.componentStroke,
              width: selected ? 1.5 : 0.7,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: CatalogRemoteImage(
              url: asset.angles[index].thumbnailUrl,
              fit: BoxFit.contain,
              loadingSize: 12,
            ),
          ),
        );
        return Semantics(
          button: true,
          selected: selected,
          label: asset.angles[index].title,
          child: Material(
            color: context.tTheme.bgColorSecondaryContainer,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => controller.selectAngle(asset.id, index),
              child: expand ? SizedBox(height: 34, child: image) : image,
            ),
          ),
        );
      });

      return SizedBox(
        height: 42,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            horizontalPadding,
            5,
            horizontalPadding,
            3,
          ),
          child: needsHorizontalScroll
              ? ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: asset.angles.length,
                  separatorBuilder: (_, _) => const SizedBox(width: separator),
                  itemBuilder: (context, index) =>
                      thumbnail(index, expand: false),
                )
              : Row(
                  children: [
                    for (var index = 0; index < asset.angles.length; index++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: index == asset.angles.length - 1
                                ? 0
                                : separator,
                          ),
                          child: thumbnail(index, expand: true),
                        ),
                      ),
                  ],
                ),
        ),
      );
    },
  );
}
