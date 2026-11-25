import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_image_viewer.dart';
import '../controllers/gallery_controller.dart';
import '../domain/catalog_asset.dart';

Future<void> openCatalogAssetPreview(
  BuildContext context,
  GalleryController controller,
  CatalogAsset asset, {
  int? initialIndex,
}) async {
  final sources = asset.angles.isEmpty
      ? [
          PoseWearRemoteImageSource(
            label: asset.title,
            loadPrimary: () => controller.loadImage(asset.imageUrl),
            loadFallback: () => controller.loadImage(asset.thumbnailUrl),
          ),
        ]
      : [
          for (final angle in asset.angles)
            PoseWearRemoteImageSource(
              label: angle.title,
              loadPrimary: () => controller.loadImage(angle.imageUrl),
              loadFallback: () => controller.loadImage(angle.thumbnailUrl),
            ),
        ];
  final opened = await PoseWearImageViewer.showRemote(
    context,
    images: sources,
    initialIndex:
        initialIndex ??
        (asset.angles.isEmpty ? 0 : controller.selectedAngleIndexFor(asset)),
  );
  if (!opened && context.mounted) {
    TToast.showText('gallery_image_error'.tr, context: context);
  }
}
