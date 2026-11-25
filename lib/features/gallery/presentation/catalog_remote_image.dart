import 'dart:typed_data';

import 'package:extended_image/extended_image.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_icons.dart';
import '../controllers/gallery_controller.dart';

class CatalogRemoteImage extends StatefulWidget {
  const CatalogRemoteImage({
    required this.url,
    required this.fit,
    this.width,
    this.height,
    this.fallbackUrl,
    this.loadingSize = 22,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? fallbackUrl;
  final double loadingSize;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<CatalogRemoteImage> createState() => _CatalogRemoteImageState();
}

class _CatalogRemoteImageState extends State<CatalogRemoteImage> {
  late Future<Uint8List> _image;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant CatalogRemoteImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        oldWidget.fallbackUrl != widget.fallbackUrl) {
      _loadImage();
    }
  }

  void _loadImage() {
    _image = Get.find<GalleryController>().loadImage(widget.url);
    _fallbackImage = null;
  }

  Future<Uint8List>? _fallbackImage;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final availableWidth = widget.width ?? constraints.maxWidth;
      final availableHeight = widget.height ?? constraints.maxHeight;
      final logicalDecodeSize = [availableWidth, availableHeight]
          .where((value) => value.isFinite && value > 0)
          .fold<double>(
            0,
            (largest, value) => value > largest ? value : largest,
          );
      final cacheWidth = logicalDecodeSize > 0
          ? (logicalDecodeSize * MediaQuery.devicePixelRatioOf(context))
                .ceil()
                .clamp(1, 1600)
          : null;
      return FutureBuilder<Uint8List>(
        key: ValueKey(widget.url),
        future: _image,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return _loadedImage(context, snapshot.requireData, cacheWidth);
          }
          if (snapshot.hasError) {
            final fallbackUrl = widget.fallbackUrl;
            if (fallbackUrl == null || fallbackUrl == widget.url) {
              return _placeholder(context, failed: true);
            }
            final fallback = _fallbackImage ??= Get.find<GalleryController>()
                .loadImage(fallbackUrl);
            return FutureBuilder<Uint8List>(
              key: ValueKey(fallbackUrl),
              future: fallback,
              builder: (context, fallbackSnapshot) {
                if (fallbackSnapshot.hasData) {
                  return _loadedImage(
                    context,
                    fallbackSnapshot.requireData,
                    cacheWidth,
                  );
                }
                if (fallbackSnapshot.hasError) {
                  return _placeholder(context, failed: true);
                }
                return _placeholder(context);
              },
            );
          }
          return _placeholder(context);
        },
      );
    },
  );

  Widget _loadedImage(BuildContext context, Uint8List bytes, int? cacheWidth) {
    final image = ExtendedImage.memory(
      bytes,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.medium,
      enableLoadState: true,
      clearMemoryCacheWhenDispose: false,
      loadStateChanged: (state) =>
          state.extendedImageLoadState == LoadState.failed
          ? _placeholder(context, failed: true)
          : null,
    );
    final onTap = widget.onTap;
    if (onTap == null) return image;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: image,
      ),
    );
  }

  Widget _placeholder(BuildContext context, {bool failed = false}) =>
      ColoredBox(
        color: context.tTheme.bgColorSecondaryContainer,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Center(
            child: failed
                ? PoseWearGlyph(
                    Assets.icons.info,
                    color: context.tTheme.textColorPlaceholder,
                  )
                : TLoading(size: widget.loadingSize),
          ),
        ),
      );
}
