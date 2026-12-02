import 'dart:async';

import 'package:easy_refresh/easy_refresh.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../controllers/gallery_controller.dart';
import '../data/catalog_asset.dart';
import 'catalog_asset_card.dart';
import 'catalog_image_preview.dart';
import 'gallery_search_page.dart';
import 'material_library_filter.dart';

class MaterialLibraryPage extends StatefulWidget {
  const MaterialLibraryPage({super.key});

  @override
  State<MaterialLibraryPage> createState() => _MaterialLibraryPageState();
}

class _MaterialLibraryPageState extends State<MaterialLibraryPage>
    with SingleTickerProviderStateMixin {
  static const _categories = [
    GalleryCategory.pose,
    GalleryCategory.outfit,
    GalleryCategory.portrait,
  ];

  late final GalleryController _controller;
  late final TabController _tabController;
  final _filterPopoverController = TPopoverController();

  @override
  void initState() {
    super.initState();
    _controller = Get.find<GalleryController>();
    _tabController = TabController(
      length: _categories.length,
      initialIndex: _indexFor(_controller.selectedCategory.value),
      vsync: this,
    )..addListener(_syncActiveCategory);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_syncActiveCategory)
      ..dispose();
    super.dispose();
  }

  int _indexFor(GalleryCategory category) => switch (category) {
    GalleryCategory.outfit || GalleryCategory.animated => 1,
    GalleryCategory.portrait => 2,
    _ => 0,
  };

  void _syncActiveCategory() {
    if (_tabController.indexIsChanging) return;
    _controller.selectLibraryCategory(_categories[_tabController.index]);
  }

  void _changeTab(int index) {
    _filterPopoverController.close();
    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 14),
          child: _buildHeader(context),
        ),
        Padding(
          key: const ValueKey('library-category-controls'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: _buildTabRow(context),
        ),
        Expanded(
          child: TTabsBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(parent: PageScrollPhysics()),
            children: [
              for (final category in _categories)
                _LibraryCategoryPage(
                  key: PageStorageKey('library-${category.name}'),
                  category: category,
                  controller: _controller,
                  onOpenDetail: _openDetail,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          'library_title'.tr,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      HeroMode(
        enabled: !MotionTokens.shouldReduce(context),
        child: Material(
          color: context.tTheme.bgColorSecondaryContainer,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: SizedBox.square(
            dimension: 48,
            child: Tooltip(
              message: 'gallery_search_action'.tr,
              child: Semantics(
                button: true,
                label: 'gallery_search_action'.tr,
                child: TButton(
                  size: TButtonSize.large,
                  shape: TButtonShape.circle,
                  variant: TButtonVariant.outline,
                  colorPreset: TButtonColorPreset.defaultTheme,
                  icon: Hero(
                    key: const ValueKey('gallery-search-hero-icon'),
                    tag: GallerySearchPage.heroTag,
                    child: PoseWearGlyph(
                      Assets.icons.search,
                      size: 20,
                      color: context.tTheme.textColorSecondary,
                    ),
                  ),
                  onPressed: _controller.beginSearch,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildTabRow(BuildContext context) => AnimatedBuilder(
    animation: _tabController,
    builder: (context, _) {
      final index = _tabController.index;
      final filterCategory = _categories[index];
      return Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Theme(
                data: _categoryTabTheme(context),
                child: TTabBar(
                  type: TTabBarType.text,
                  style: TTabBarStyle.filled,
                  itemStyle: TTabBarItemStyle.label,
                  useSafeArea: false,
                  indicatorAnimation: MotionTokens.shouldReduce(context)
                      ? TTabBarIndicatorAnimation.none
                      : TTabBarIndicatorAnimation.elastic,
                  animationDuration: MotionTokens.shouldReduce(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  value: index,
                  onChanged: _changeTab,
                  navigationTabs: [
                    _categoryTabConfig(context, 'category_pose'),
                    _categoryTabConfig(context, 'category_outfit'),
                    _categoryTabConfig(context, 'category_portrait'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildFilterAnchor(context, filterCategory),
        ],
      );
    },
  );

  Widget _buildFilterAnchor(BuildContext context, GalleryCategory category) {
    final popoverWidth = (MediaQuery.sizeOf(context).width - 32)
        .clamp(280.0, 320.0)
        .toDouble();
    return Theme(
      data: _filterPopoverTheme(context),
      child: TPopoverAnchor(
        controller: _filterPopoverController,
        placement: TPopoverPlacement.bottomRight,
        colorPreset: TPopoverColorPreset.light,
        showArrow: false,
        width: popoverWidth,
        closeOnClickOutside: true,
        closeOnScroll: true,
        content: MaterialLibraryFilterPopover(
          category: category,
          controller: _controller,
          onClose: _filterPopoverController.close,
        ),
        builder: (context, popoverController, _) => MaterialLibraryFilterButton(
          category: category,
          controller: _controller,
          popoverController: popoverController,
          enabled: true,
        ),
      ),
    );
  }

  ThemeData _categoryTabTheme(BuildContext context) {
    final theme = Theme.of(context);
    final extensions = theme.extensions.values
        .where((extension) => extension is! TTabBarThemeData)
        .toList();
    extensions.add(
      TTabBarThemeData(
        barHeight: 48,
        selectedBgColor: context.tTheme.brandColor,
        unselectedBgColor: Colors.transparent,
        backgroundColor: context.tTheme.bgColorSecondaryContainer,
        dividerHeight: 0,
      ),
    );
    return theme.copyWith(extensions: extensions);
  }

  TTabBarItemConfig _categoryTabConfig(
    BuildContext context,
    String translationKey,
  ) => TTabBarItemConfig(
    tabText: translationKey.tr,
    selectTabTextStyle: const TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    ),
    unselectTabTextStyle: TextStyle(
      color: context.tTheme.textColorPrimary,
      fontWeight: FontWeight.w500,
    ),
  );

  ThemeData _filterPopoverTheme(BuildContext context) {
    final theme = Theme.of(context);
    final extensions = theme.extensions.values
        .where((extension) => extension is! TPopoverThemeData)
        .toList();
    extensions.add(
      TPopoverThemeData(
        backgroundColor: context.tTheme.bgColorContainer,
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(16),
        offset: 8,
      ),
    );
    return theme.copyWith(extensions: extensions);
  }

  void _openDetail(CatalogAsset asset) {
    Get.toNamed<void>(AppRoutes.catalogDetail, arguments: asset.id);
  }
}

class _LibraryCategoryPage extends StatelessWidget {
  const _LibraryCategoryPage({
    required this.category,
    required this.controller,
    required this.onOpenDetail,
    super.key,
  });

  final GalleryCategory category;
  final GalleryController controller;
  final ValueChanged<CatalogAsset> onOpenDetail;

  Future<IndicatorResult> _refresh() async {
    final succeeded = await controller.refreshCatalog();
    return succeeded ? IndicatorResult.success : IndicatorResult.fail;
  }

  Future<IndicatorResult> _loadMore() async {
    await Future<void>.delayed(Duration.zero);
    final hasMore = controller.loadMoreFor(category);
    return hasMore ? IndicatorResult.success : IndicatorResult.noMore;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Obx(() {
      final items = controller.visibleAssetsFor(category);
      final count = controller.filteredAssetsFor(category).length;
      final resourceCount = controller.filteredResourceCountFor(category);
      final countLabel = category == GalleryCategory.pose
          ? 'library_count_pose'.trParams({
              'images': '$resourceCount',
              'groups': '$count',
            })
          : 'library_count'.trParams({'count': '$count'});
      final loading = controller.isLoading.value && !controller.hasLoaded.value;
      final loadError = controller.lastError.value;

      return EasyRefresh(
        header: BuilderHeader(
          triggerOffset: 56,
          clamping: false,
          position: IndicatorPosition.behind,
          builder: (context, state) =>
              _RefreshIndicator(state: state, label: _headerLabel(state)),
        ),
        footer: BuilderFooter(
          triggerOffset: 56,
          clamping: false,
          position: IndicatorPosition.behind,
          processedDuration: Duration.zero,
          builder: (context, state) =>
              _RefreshIndicator(state: state, label: _footerLabel(state)),
        ),
        onRefresh: _refresh,
        onLoad: _loadMore,
        child: CustomScrollView(
          key: PageStorageKey('library-scroll-${category.name}'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        countLabel,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.tTheme.textColorSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: TLoading(size: 28)),
              )
            else if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _LibraryEmptyState(
                  category: category,
                  hasError: loadError.isNotEmpty,
                  message: loadError.isNotEmpty ? loadError : null,
                  onRetry: controller.retryLoad,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 92 + bottomInset),
                sliver: SliverGrid.builder(
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.70,
                  ),
                  itemBuilder: (context, index) {
                    final asset = items[index];
                    return CatalogAssetCard(
                      asset: asset,
                      showCategoryTag: false,
                      onTap: () => onOpenDetail(asset),
                      onImageTap: () => unawaited(
                        openCatalogAssetPreview(context, controller, asset),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      );
    });
  }

  String _headerLabel(IndicatorState state) => switch (state.mode) {
    IndicatorMode.drag => 'refresh_pull'.tr,
    IndicatorMode.armed || IndicatorMode.ready => 'refresh_release'.tr,
    IndicatorMode.processing => 'refresh_loading'.tr,
    IndicatorMode.processed when state.result == IndicatorResult.fail =>
      'refresh_failed'.tr,
    IndicatorMode.processed => 'refresh_complete'.tr,
    _ => '',
  };

  String _footerLabel(IndicatorState state) => switch (state.mode) {
    IndicatorMode.drag => 'load_pull'.tr,
    IndicatorMode.armed || IndicatorMode.ready => 'load_release'.tr,
    IndicatorMode.processing => 'load_loading'.tr,
    IndicatorMode.processed when state.result == IndicatorResult.noMore =>
      'load_no_more'.tr,
    IndicatorMode.processed when state.result == IndicatorResult.fail =>
      'load_failed'.tr,
    IndicatorMode.processed => 'load_complete'.tr,
    _ => '',
  };
}

class _RefreshIndicator extends StatelessWidget {
  const _RefreshIndicator({required this.state, required this.label});

  final IndicatorState state;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (state.mode == IndicatorMode.inactive ||
        state.mode == IndicatorMode.done ||
        label.isEmpty) {
      return const SizedBox.shrink();
    }
    final showSpinner =
        state.mode == IndicatorMode.ready ||
        state.mode == IndicatorMode.processing;
    return SizedBox(
      height: 54,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSpinner) ...[TLoading(size: 18), const SizedBox(width: 8)],
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.tTheme.textColorSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryEmptyState extends StatelessWidget {
  const _LibraryEmptyState({
    required this.category,
    required this.hasError,
    required this.onRetry,
    this.message,
  });

  final GalleryCategory category;
  final bool hasError;
  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (artwork, title, body) = switch (category) {
      GalleryCategory.outfit => (
        Assets.icons.libraryEmptyOutfit,
        'library_empty_outfit_title'.tr,
        'library_empty_outfit_body'.tr,
      ),
      GalleryCategory.portrait => (
        Assets.icons.libraryEmptyPortrait,
        'library_empty_portrait_title'.tr,
        'library_empty_portrait_body'.tr,
      ),
      _ => (
        Assets.icons.libraryEmptyPose,
        'library_empty_pose_title'.tr,
        'library_empty_pose_body'.tr,
      ),
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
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
                  color: context.tTheme.componentStroke.withValues(alpha: 0.72),
                ),
              ),
              alignment: Alignment.center,
              child: PoseWearArtwork(asset: artwork, size: 202),
            ),
            const SizedBox(height: 20),
            Text(
              hasError ? 'gallery_load_error'.tr : title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.tTheme.textColorSecondary,
                height: 1.4,
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 14),
              TButton(
                variant: TButtonVariant.outline,
                onPressed: onRetry,
                child: Text('gallery_retry'.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
