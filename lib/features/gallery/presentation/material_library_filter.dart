import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_icons.dart';
import '../controllers/gallery_controller.dart';
import '../domain/catalog_asset.dart';
import '../domain/library_filter.dart';

class MaterialLibraryFilterButton extends StatelessWidget {
  const MaterialLibraryFilterButton({
    required this.category,
    required this.controller,
    required this.popoverController,
    required this.enabled,
    super.key,
  });

  final GalleryCategory category;
  final GalleryController controller;
  final TPopoverController popoverController;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return _buildButton(context, activeCount: 0);
    }
    return Obx(
      () => _buildButton(
        context,
        activeCount: controller.activeFilterCountFor(category),
      ),
    );
  }

  Widget _buildButton(BuildContext context, {required int activeCount}) {
    final active = enabled && activeCount > 0;
    final label = !enabled
        ? 'filter_unavailable'.tr
        : active
        ? 'filter_active_count'.trParams({'count': '$activeCount'})
        : 'filter_open'.tr;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: active,
        label: label,
        child: SizedBox.square(
          dimension: 48,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: TButton(
                  key: ValueKey('library-filter-button-${category.name}'),
                  size: TButtonSize.large,
                  shape: TButtonShape.circle,
                  variant: TButtonVariant.fill,
                  onPressed: !enabled
                      ? null
                      : popoverController.isOpen
                      ? popoverController.close
                      : popoverController.open,
                  style: ButtonStyle(
                    minimumSize: const WidgetStatePropertyAll(Size.square(48)),
                    fixedSize: const WidgetStatePropertyAll(Size.square(48)),
                    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                    backgroundColor: WidgetStatePropertyAll(
                      active
                          ? context.tTheme.brandColor
                          : context.tTheme.bgColorSecondaryContainer,
                    ),
                    side: WidgetStatePropertyAll(
                      BorderSide(
                        color: active
                            ? context.tTheme.brandColor
                            : context.tTheme.componentStroke,
                      ),
                    ),
                  ),
                  icon: PoseWearGlyph(
                    Assets.icons.filter,
                    size: 22,
                    color: active
                        ? Colors.white
                        : enabled
                        ? context.tTheme.textColorSecondary
                        : context.tTheme.textColorDisabled,
                  ),
                ),
              ),
              if (active)
                Positioned(
                  key: const ValueKey('library-filter-active-badge'),
                  top: -1,
                  right: -1,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 19,
                      minHeight: 19,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.tTheme.bgColorContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: context.tTheme.brandColor,
                        width: 1.5,
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        '$activeCount',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: context.tTheme.brandColor,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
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
}

class MaterialLibraryFilterPopover extends StatefulWidget {
  const MaterialLibraryFilterPopover({
    required this.category,
    required this.controller,
    required this.onClose,
    super.key,
  });

  final GalleryCategory category;
  final GalleryController controller;
  final VoidCallback onClose;

  @override
  State<MaterialLibraryFilterPopover> createState() =>
      _MaterialLibraryFilterPopoverState();
}

class _MaterialLibraryFilterPopoverState
    extends State<MaterialLibraryFilterPopover> {
  late PoseSourceFilter _poseSource;
  late Set<PoseCategoryFilter> _poseCategories;
  CatalogGender? _outfitGender;
  late Set<OutfitCategoryFilter> _outfitCategories;
  late bool _showAdultContent;

  bool get _isPose =>
      widget.category != GalleryCategory.outfit &&
      widget.category != GalleryCategory.animated;

  @override
  void initState() {
    super.initState();
    _poseSource = widget.controller.selectedPoseSource.value;
    _poseCategories = {...widget.controller.selectedPoseCategories};
    _outfitGender = widget.controller.selectedOutfitGender.value;
    _outfitCategories = {...widget.controller.selectedOutfitCategories};
    _showAdultContent = widget.controller.showAdultContent.value;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey('library-filter-popover-${widget.category.name}'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'filter_title'.tr,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TButton(
              size: TButtonSize.small,
              variant: TButtonVariant.text,
              onPressed: _resetDraft,
              child: Text('filter_reset'.tr),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_isPose)
          _buildPoseFilters(context)
        else
          _buildOutfitFilters(context),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.tTheme.bgColorSecondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'gallery_adult'.tr,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: context.tTheme.textColorPrimary),
                  ),
                ),
                TSwitch(
                  key: const ValueKey('filter-adult-content'),
                  size: TSwitchSize.small,
                  value: _showAdultContent,
                  onChanged: (value) =>
                      setState(() => _showAdultContent = value),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: TButton(
                size: TButtonSize.medium,
                variant: TButtonVariant.outline,
                onPressed: widget.onClose,
                style: _footerButtonStyle(context, selected: false),
                child: Text('common_cancel'.tr),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TButton(
                size: TButtonSize.medium,
                variant: TButtonVariant.fill,
                colorPreset: TButtonColorPreset.primary,
                onPressed: _applyDraft,
                style: _footerButtonStyle(context, selected: true),
                child: Text('common_done'.tr),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPoseFilters(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionLabel('filter_pose_source'.tr),
      const SizedBox(height: 8),
      _SegmentedChoices<PoseSourceFilter>(
        value: _poseSource,
        options: const [
          (PoseSourceFilter.all, 'category_all'),
          (PoseSourceFilter.standard, 'filter_pose_standard'),
          (PoseSourceFilter.deep, 'filter_pose_deep'),
        ],
        onChanged: (value) => setState(() => _poseSource = value),
      ),
      const SizedBox(height: 16),
      _SectionLabel('filter_pose_category'.tr),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _FilterChoiceButton(
            key: const ValueKey('filter-pose-all'),
            label: 'category_all'.tr,
            selected: _poseCategories.isEmpty,
            onPressed: () => setState(_poseCategories.clear),
          ),
          for (final option in const [
            (PoseCategoryFilter.standing, 'filter_standing'),
            (PoseCategoryFilter.sitting, 'filter_sitting'),
            (PoseCategoryFilter.duo, 'filter_duo'),
          ])
            _FilterChoiceButton(
              key: ValueKey('filter-pose-${option.$1.name}'),
              label: option.$2.tr,
              selected: _poseCategories.contains(option.$1),
              onPressed: () =>
                  setState(() => _toggleSet(_poseCategories, option.$1)),
            ),
        ],
      ),
    ],
  );

  Widget _buildOutfitFilters(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionLabel('filter_outfit_gender'.tr),
      const SizedBox(height: 8),
      _SegmentedChoices<CatalogGender?>(
        value: _outfitGender,
        options: const [
          (null, 'category_all'),
          (CatalogGender.female, 'filter_female'),
          (CatalogGender.male, 'filter_male'),
        ],
        onChanged: (value) => setState(() => _outfitGender = value),
      ),
      const SizedBox(height: 16),
      _SectionLabel('filter_outfit_category'.tr),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _FilterChoiceButton(
            key: const ValueKey('filter-outfit-all'),
            label: 'category_all'.tr,
            selected: _outfitCategories.isEmpty,
            onPressed: () => setState(_outfitCategories.clear),
          ),
          for (final option in const [
            (OutfitCategoryFilter.spring, 'filter_spring'),
            (OutfitCategoryFilter.summer, 'filter_summer'),
            (OutfitCategoryFilter.autumn, 'filter_autumn'),
            (OutfitCategoryFilter.winter, 'filter_winter'),
            (OutfitCategoryFilter.underwear, 'filter_underwear'),
            (OutfitCategoryFilter.party, 'filter_party'),
            (OutfitCategoryFilter.swimwear, 'filter_swimwear'),
            (OutfitCategoryFilter.sexy, 'filter_sexy'),
          ])
            _FilterChoiceButton(
              key: ValueKey('filter-outfit-${option.$1.name}'),
              label: option.$2.tr,
              selected: _outfitCategories.contains(option.$1),
              onPressed: () =>
                  setState(() => _toggleSet(_outfitCategories, option.$1)),
            ),
        ],
      ),
    ],
  );

  void _resetDraft() {
    setState(() {
      if (_isPose) {
        _poseSource = PoseSourceFilter.standard;
        _poseCategories.clear();
      } else {
        _outfitGender = null;
        _outfitCategories.clear();
      }
      _showAdultContent = false;
    });
  }

  void _applyDraft() {
    widget.controller.setAdultContentVisible(_showAdultContent);
    if (_isPose) {
      widget.controller.applyPoseFilter(
        source: _poseSource,
        categories: _poseCategories,
      );
    } else {
      widget.controller.applyOutfitFilter(
        gender: _outfitGender,
        categories: _outfitCategories,
      );
    }
    widget.onClose();
  }

  void _toggleSet<T>(Set<T> values, T value) {
    if (!values.remove(value)) values.add(value);
  }

  ButtonStyle _footerButtonStyle(
    BuildContext context, {
    required bool selected,
  }) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    backgroundColor: selected
        ? WidgetStatePropertyAll(context.tTheme.brandColor)
        : WidgetStatePropertyAll(Colors.transparent),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      color: context.tTheme.textColorPrimary,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _SegmentedChoices<T> extends StatelessWidget {
  const _SegmentedChoices({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.tTheme.bgColorSecondaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (var index = 0; index < options.length; index++) ...[
            if (index > 0) const SizedBox(width: 4),
            Expanded(
              child: TButton(
                key: ValueKey('filter-choice-${options[index].$1}'),
                size: TButtonSize.small,
                variant: TButtonVariant.text,
                onPressed: () => onChanged(options[index].$1),
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(
                    Size.fromHeight(32),
                  ),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 6),
                  ),
                  backgroundColor: WidgetStatePropertyAll(
                    value == options[index].$1
                        ? context.tTheme.brandColor
                        : Colors.transparent,
                  ),
                  foregroundColor: WidgetStatePropertyAll(
                    value == options[index].$1
                        ? Colors.white
                        : context.tTheme.textColorSecondary,
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
                child: Text(options[index].$2.tr, maxLines: 1),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _FilterChoiceButton extends StatelessWidget {
  const _FilterChoiceButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TButton(
    size: TButtonSize.small,
    shape: TButtonShape.round,
    variant: TButtonVariant.outline,
    icon: selected
        ? PoseWearGlyph(
            Assets.icons.check,
            size: 14,
            color: context.tTheme.brandColor,
          )
        : null,
    onPressed: onPressed,
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12),
      ),
      backgroundColor: WidgetStatePropertyAll(
        selected
            ? context.tTheme.brandColorLight
            : context.tTheme.bgColorSecondaryContainer,
      ),
      foregroundColor: WidgetStatePropertyAll(
        selected
            ? context.tTheme.brandColor
            : context.tTheme.textColorSecondary,
      ),
      side: WidgetStatePropertyAll(
        BorderSide(
          color: selected ? context.tTheme.brandColor : Colors.transparent,
        ),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
    ),
    child: Text(label, maxLines: 1),
  );
}
