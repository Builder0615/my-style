import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../core/design_system/posewear_search_field.dart';
import '../controllers/gallery_controller.dart';
import 'catalog_image_preview.dart';
import 'catalog_remote_image.dart';

class GallerySearchPage extends StatefulWidget {
  const GallerySearchPage({super.key});

  static const heroTag = 'gallery-search-field';

  @override
  State<GallerySearchPage> createState() => _GallerySearchPageState();
}

class _GallerySearchPageState extends State<GallerySearchPage> {
  final _focusNode = FocusNode();
  final _controller = Get.find<GalleryController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(MotionTokens.routeEnterDuration, () {
        if (mounted) _focusNode.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tTheme.bgColorPage,
    appBar: PoseWearAppBar(
      onBack: () => Get.back<void>(),
      centerTitle: false,
      title: PoseWearSearchField(
        controller: _controller.searchController,
        focusNode: _focusNode,
        heroTag: GallerySearchPage.heroTag,
        heroEnabled: !MotionTokens.shouldReduce(context),
        hintText: 'gallery_search'.tr,
        suffix: Obx(
          () => _controller.searchText.value.isEmpty
              ? const SizedBox.shrink()
              : PoseWearIconButton(
                  asset: Assets.icons.close,
                  semanticLabel: 'search_clear'.tr,
                  onPressed: _controller.clearSearch,
                  color: context.tTheme.textColorSecondary,
                ),
        ),
        onChanged: _controller.updateSearch,
      ),
    ),
    body: Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Obx(() => _buildResults(context)),
    ),
  );

  Widget _buildResults(BuildContext context) {
    final query = _controller.searchText.value.trim();
    final assets = _controller.visibleSearchResults;

    if (_controller.isLoading.value && !_controller.hasLoaded.value) {
      return const Center(child: TLoading(size: 28));
    }
    if (_controller.lastError.value.isNotEmpty && assets.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_controller.lastError.value, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TButton(
                onPressed: _controller.retryLoad,
                child: Text('gallery_retry'.tr),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        if (query.isEmpty) ...[
          Text(
            'gallery_search_popular'.tr,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _searchTag(context, 'search_term_walk'.tr),
              _searchTag(context, 'search_term_linen'.tr),
              _searchTag(context, 'search_term_portrait'.tr),
            ],
          ),
          const SizedBox(height: 24),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                query.isEmpty
                    ? 'gallery_search_recommended'.tr
                    : 'gallery_search_results'.tr,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${_controller.searchResults.length}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.tTheme.textColorPlaceholder),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (assets.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 56),
            child: Center(
              child: Text(
                'gallery_empty'.tr,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.tTheme.textColorSecondary),
              ),
            ),
          )
        else
          for (final asset in assets)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: TCell(
                  image: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CatalogRemoteImage(
                      url: _controller.thumbnailUrlFor(asset),
                      fallbackUrl: _controller.imageUrlFor(asset),
                      width: 54,
                      height: 54,
                      fit: BoxFit.contain,
                      loadingSize: 16,
                      semanticLabel: 'gallery_image_fullscreen'.tr,
                      onTap: () => unawaited(
                        openCatalogAssetPreview(context, _controller, asset),
                      ),
                    ),
                  ),
                  title: Text(
                    asset.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(asset.categoryLabel),
                  trailing: PoseWearGlyph(
                    Assets.icons.chevronRight,
                    color: context.tTheme.textColorPlaceholder,
                    size: 16,
                  ),
                  arrow: false,
                  onTap: () {
                    Get.toNamed(AppRoutes.catalogDetail, arguments: asset.id);
                  },
                ),
              ),
            ),
        if (_controller.hasMoreSearchResults)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: TButton(
                variant: TButtonVariant.outline,
                onPressed: _controller.loadMore,
                child: Text('gallery_load_more'.tr),
              ),
            ),
          ),
      ],
    );
  }

  Widget _searchTag(BuildContext context, String label) => TTag(
    label,
    icon: null,
    colorPreset: TTagColorPreset.defaultTheme,
    variant: TTagVariant.light,
    shape: TTagShape.round,
    needCloseIcon: false,
    onTap: () => _controller.updateSearch(label),
  );
}
