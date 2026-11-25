import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'motion_tokens.dart';

typedef PoseWearImageBytesLoader = Future<Uint8List> Function();

class PoseWearRemoteImageSource {
  const PoseWearRemoteImageSource({
    required this.label,
    required this.loadPrimary,
    this.loadFallback,
  });

  final String label;
  final PoseWearImageBytesLoader loadPrimary;
  final PoseWearImageBytesLoader? loadFallback;
}

/// Shared full-screen image viewer with pinch zoom and gesture-only dismissal.
///
/// A single tap on an image or Android back dismisses the viewer.
/// `PhotoViewGallery` owns pinch, pan, double-tap zoom, and horizontal paging.
abstract final class PoseWearImageViewer {
  static Future<void> showMemory(
    BuildContext context, {
    required List<Uint8List> images,
    List<String>? labels,
    int initialIndex = 0,
  }) {
    if (images.isEmpty) return Future<void>.value();
    if (labels != null && labels.length != images.length) {
      throw ArgumentError.value(
        labels,
        'labels',
        'must have the same length as images',
      );
    }
    final navigator = Navigator.of(context, rootNavigator: true);
    final reduceMotion = MotionTokens.shouldReduce(context);
    return navigator.push<void>(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: 'posewear-image-viewer'),
        transitionDuration: reduceMotion
            ? Duration.zero
            : MotionTokens.routeEnterDuration,
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : MotionTokens.routeExitDuration,
        pageBuilder: (_, _, _) => _PoseWearPhotoViewGallery(
          images: List<Uint8List>.unmodifiable(images),
          labels: labels == null ? null : List<String>.unmodifiable(labels),
          initialIndex: initialIndex.clamp(0, images.length - 1).toInt(),
        ),
        transitionsBuilder: (_, animation, _, child) => reduceMotion
            ? child
            : FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: MotionTokens.routeCurve,
                ),
                child: child,
              ),
      ),
    );
  }

  static Future<bool> showRemote(
    BuildContext context, {
    required List<PoseWearRemoteImageSource> images,
    int initialIndex = 0,
  }) async {
    if (images.isEmpty) return false;
    try {
      final bytes = await Future.wait(images.map(_loadWithFallback));
      if (!context.mounted) return false;
      await showMemory(
        context,
        images: bytes,
        labels: [for (final image in images) image.label],
        initialIndex: initialIndex,
      );
      return true;
    } on Object {
      return false;
    }
  }

  static Future<Uint8List> _loadWithFallback(
    PoseWearRemoteImageSource image,
  ) async {
    try {
      return await image.loadPrimary();
    } on Object {
      final fallback = image.loadFallback;
      if (fallback == null) rethrow;
      return fallback();
    }
  }
}

class _PoseWearPhotoViewGallery extends StatefulWidget {
  const _PoseWearPhotoViewGallery({
    required this.images,
    required this.labels,
    required this.initialIndex,
  });

  final List<Uint8List> images;
  final List<String>? labels;
  final int initialIndex;

  @override
  State<_PoseWearPhotoViewGallery> createState() =>
      _PoseWearPhotoViewGalleryState();
}

class _PoseWearPhotoViewGalleryState extends State<_PoseWearPhotoViewGallery> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late final List<PhotoViewController> _photoControllers = [
    for (final _ in widget.images) PhotoViewController(),
  ];
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _photoControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final label = widget.labels?[_index];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          key: const ValueKey('posewear-image-viewer'),
          fit: StackFit.expand,
          children: [
            PhotoViewGallery.builder(
              key: const ValueKey('posewear-image-photo-view-gallery'),
              pageController: _pageController,
              itemCount: widget.images.length,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
              scrollPhysics: const BouncingScrollPhysics(),
              wantKeepAlive: true,
              onPageChanged: (index) {
                if (index != _index) setState(() => _index = index);
              },
              loadingBuilder: (_, _) => const Center(
                child: TLoading(size: 24, icon: TLoadingIcon.circle),
              ),
              builder: (context, index) => PhotoViewGalleryPageOptions(
                imageProvider: MemoryImage(widget.images[index]),
                semanticLabel: widget.labels?[index],
                controller: _photoControllers[index],
                initialScale: PhotoViewComputedScale.contained,
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 4,
                basePosition: Alignment.center,
                filterQuality: FilterQuality.high,
                gestureDetectorBehavior: HitTestBehavior.opaque,
                onTapUp: (_, _, _) => Navigator.of(context).maybePop(),
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    'gallery_image_error'.tr,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: viewPadding.top + 92,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xB3000000), Color(0x00000000)],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: viewPadding.top + 12,
              left: 24,
              right: 24,
              child: IgnorePointer(
                child: Column(
                  children: [
                    if (label != null && label.isNotEmpty)
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (widget.images.length > 1) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${_index + 1}/${widget.images.length}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
