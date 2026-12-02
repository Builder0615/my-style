import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../controllers/gallery_controller.dart';
import '../data/catalog_asset.dart';
import 'catalog_remote_image.dart';

class CatalogAssetCard extends GetView<GalleryController> {
  const CatalogAssetCard({
    required this.asset,
    required this.onTap,
    this.onImageTap,
    this.showCategoryTag = false,
    super.key,
  });

  final CatalogAsset asset;
  final VoidCallback onTap;
  final VoidCallback? onImageTap;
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
                _buildPrimaryImage(),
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
              ],
            ),
          ),
          if (asset.category == GalleryCategory.pose)
            Obx(() {
              final angles = controller.anglesFor(asset);
              if (angles.length <= 1) return const SizedBox.shrink();
              return _AngleThumbnails(asset: asset, angles: angles);
            })
          else if (asset.angles.length > 1)
            _AngleThumbnails(asset: asset, angles: asset.angles),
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

  Widget _buildPrimaryImage() {
    if (asset.category != GalleryCategory.pose) {
      return CatalogRemoteImage(
        url: asset.thumbnailUrl,
        fallbackUrl: asset.imageUrl,
        fit: BoxFit.contain,
        onTap: onImageTap,
        semanticLabel: 'gallery_image_fullscreen'.tr,
      );
    }
    return Obx(() {
      final angles = controller.anglesFor(asset);
      return CatalogRemoteImage(
        url: angles.isEmpty
            ? asset.thumbnailUrl
            : controller.thumbnailUrlFor(asset),
        fallbackUrl: angles.isEmpty
            ? asset.imageUrl
            : controller.imageUrlFor(asset),
        fit: BoxFit.contain,
        onTap: onImageTap,
        semanticLabel: 'gallery_image_fullscreen'.tr,
      );
    });
  }
}

class _AngleThumbnails extends GetView<GalleryController> {
  const _AngleThumbnails({required this.asset, required this.angles});

  final CatalogAsset asset;
  final List<CatalogAngle> angles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const horizontalPadding = 9.0;
      const separator = 6.0;
      const minimumWidth = 36.0;
      final availableWidth = constraints.maxWidth - horizontalPadding * 2;
      final contentWidth =
          angles.length * minimumWidth + (angles.length - 1) * separator;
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
              url: angles[index].thumbnailUrl,
              fit: BoxFit.contain,
              loadingSize: 12,
            ),
          ),
        );
        return Semantics(
          button: true,
          selected: selected,
          label: angles[index].title,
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
                  itemCount: angles.length,
                  separatorBuilder: (_, _) => const SizedBox(width: separator),
                  itemBuilder: (context, index) =>
                      thumbnail(index, expand: false),
                )
              : Row(
                  children: [
                    for (var index = 0; index < angles.length; index++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: index == angles.length - 1 ? 0 : separator,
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
