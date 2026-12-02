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
    if (!enabled) return _buildButton(context, activeCount: 0);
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
                    key: ValueKey('library-filter-glyph-${category.name}'),
                    Assets.icons.filter,
                    size: 18,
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
  late PoseRenderFilter _poseRender;
  String? _poseLine;
  String? _poseCategory;
  String? _poseAngle;
  CatalogGender? _outfitGender;
  late Set<OutfitCategoryFilter> _outfitCategories;
  String? _portraitSection;
  String? _portraitHairLength;
  String? _portraitHairStyle;
  bool _popularOnly = false;
  late bool _showAdultContent;

  bool get _isPose => widget.category == GalleryCategory.pose;

  bool get _isPortrait => widget.category == GalleryCategory.portrait;

  @override
  void initState() {
    super.initState();
    _poseRender = widget.controller.selectedPoseRender.value;
    _poseLine = widget.controller.selectedPoseLine.value;
    _poseCategory = widget.controller.selectedPoseCategory.value;
    _poseAngle = widget.controller.selectedPoseAngle.value;
    _outfitGender = widget.controller.selectedOutfitGender.value;
    _outfitCategories = {...widget.controller.selectedOutfitCategories};
    _portraitSection = widget.controller.selectedPortraitSection.value;
    _portraitHairLength = widget.controller.selectedPortraitHairLength.value;
    _portraitHairStyle = widget.controller.selectedPortraitHairStyle.value;
    _popularOnly = widget.controller.showPopularPortraitsOnly.value;
    _showAdultContent = widget.controller.showAdultContent.value;
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    return ConstrainedBox(
      key: ValueKey('library-filter-popover-${widget.category.name}'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isPose)
                    _buildPoseFilters(context)
                  else if (_isPortrait)
                    _buildPortraitFilters(context)
                  else
                    _buildOutfitFilters(context),
                  const SizedBox(height: 16),
                  _buildAdultSwitch(context),
                ],
              ),
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Row(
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
  );

  Widget _buildPoseFilters(BuildContext context) {
    final renderOptions = widget.controller.poseRenderOptions(
      includeAdult: _showAdultContent,
      render: _poseRender,
      line: _poseLine,
      category: _poseCategory,
      angle: _poseAngle,
    );
    final lineOptions = widget.controller.poseLineOptions(
      includeAdult: _showAdultContent,
      render: _poseRender,
      category: _poseCategory,
      angle: _poseAngle,
    );
    final categoryOptions = widget.controller.poseCategoryOptions(
      includeAdult: _showAdultContent,
      render: _poseRender,
      line: _poseLine,
      angle: _poseAngle,
    );
    final angleOptions = widget.controller.poseAngleOptions(
      includeAdult: _showAdultContent,
      render: _poseRender,
      line: _poseLine,
      category: _poseCategory,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel('filter_pose_render'.tr),
        const SizedBox(height: 8),
        _SegmentedChoices<PoseRenderFilter>(
          value: _poseRender,
          options: [
            for (final option in renderOptions)
              (
                PoseRenderFilter.values.byName(option.value!),
                _optionLabel(option),
              ),
          ],
          onChanged: (value) => setState(() => _poseRender = value),
        ),
        const SizedBox(height: 16),
        _SectionLabel('filter_pose_line'.tr),
        const SizedBox(height: 8),
        _ChoiceWrap(
          options: lineOptions,
          selectedValue: _poseLine,
          keyPrefix: 'filter-pose-line',
          onPressed: (value) => setState(() {
            _poseLine = value;
            _poseCategory = null;
          }),
        ),
        const SizedBox(height: 16),
        _SectionLabel('filter_pose_category'.tr),
        const SizedBox(height: 8),
        _ChoiceWrap(
          options: categoryOptions,
          selectedValue: _poseCategory,
          keyPrefix: 'filter-pose-category',
          onPressed: (value) => setState(() => _poseCategory = value),
        ),
        const SizedBox(height: 16),
        _SectionLabel('filter_pose_angle'.tr),
        const SizedBox(height: 8),
        _ChoiceWrap(
          options: angleOptions,
          selectedValue: _poseAngle,
          keyPrefix: 'filter-pose-angle',
          onPressed: (value) => setState(() => _poseAngle = value),
        ),
      ],
    );
  }

  Widget _buildPortraitFilters(BuildContext context) {
    final sectionOptions = widget.controller.portraitSectionOptions(
      includeAdult: _showAdultContent,
      hairLength: _portraitHairLength,
      hairStyle: _portraitHairStyle,
      popularOnly: _popularOnly,
    );
    final lengthOptions = widget.controller.portraitHairLengthOptions(
      includeAdult: _showAdultContent,
      section: _portraitSection,
      hairStyle: _portraitHairStyle,
      popularOnly: _popularOnly,
    );
    final styleOptions = widget.controller.portraitHairStyleOptions(
      includeAdult: _showAdultContent,
      section: _portraitSection,
      hairLength: _portraitHairLength,
      popularOnly: _popularOnly,
    );
    final popularCount = widget.controller.portraitPopularCount(
      includeAdult: _showAdultContent,
      popularOnly: true,
      section: _portraitSection,
      hairLength: _portraitHairLength,
      hairStyle: _portraitHairStyle,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel('filter_portrait_section'.tr),
        const SizedBox(height: 8),
        _ChoiceWrap(
          options: sectionOptions,
          selectedValue: _portraitSection,
          keyPrefix: 'filter-portrait-section',
          onPressed: (value) => setState(() {
            _portraitSection = value;
            _portraitHairStyle = null;
          }),
        ),
        const SizedBox(height: 16),
        _SectionLabel('filter_portrait_hair_length'.tr),
        const SizedBox(height: 8),
        _ChoiceWrap(
          options: lengthOptions,
          selectedValue: _portraitHairLength,
          keyPrefix: 'filter-portrait-length',
          onPressed: (value) => setState(() {
            _portraitHairLength = value;
            _portraitHairStyle = null;
          }),
        ),
        const SizedBox(height: 16),
        _SectionLabel('filter_portrait_hair_style'.tr),
        const SizedBox(height: 8),
        _ChoiceWrap(
          options: styleOptions,
          selectedValue: _portraitHairStyle,
          keyPrefix: 'filter-portrait-style',
          onPressed: (value) => setState(() => _portraitHairStyle = value),
        ),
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
                    '${'filter_portrait_popular'.tr} ($popularCount)',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: context.tTheme.textColorPrimary),
                  ),
                ),
                TSwitch(
                  key: const ValueKey('filter-portrait-popular'),
                  size: TSwitchSize.small,
                  value: _popularOnly,
                  onChanged: (value) => setState(() => _popularOnly = value),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutfitFilters(BuildContext context) {
    final genderOptions = widget.controller.outfitGenderOptions(
      includeAdult: _showAdultContent,
      categories: _outfitCategories,
    );
    final categoryOptions = widget.controller.outfitCategoryOptions(
      includeAdult: _showAdultContent,
      gender: _outfitGender,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel('filter_outfit_gender'.tr),
        const SizedBox(height: 8),
        _SegmentedChoices<CatalogGender?>(
          value: _outfitGender,
          options: [
            for (final option in genderOptions)
              (
                option.value == null
                    ? null
                    : CatalogGender.values.byName(option.value!),
                _optionLabel(option),
              ),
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
            for (final option in categoryOptions)
              _FilterChoiceButton(
                key: ValueKey(
                  'filter-outfit-category-${option.value ?? 'all'}',
                ),
                label: _optionLabel(option),
                selected: option.value == null
                    ? _outfitCategories.isEmpty
                    : _outfitCategories.contains(
                        OutfitCategoryFilter.values.byName(option.value!),
                      ),
                onPressed: () => setState(() {
                  if (option.value == null) {
                    _outfitCategories.clear();
                  } else {
                    _toggleSet(
                      _outfitCategories,
                      OutfitCategoryFilter.values.byName(option.value!),
                    );
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdultSwitch(BuildContext context) => DecoratedBox(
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
            onChanged: (value) => setState(() => _showAdultContent = value),
          ),
        ],
      ),
    ),
  );

  Widget _buildFooter(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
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
  );

  void _resetDraft() {
    setState(() {
      if (_isPose) {
        _poseRender = PoseRenderFilter.model;
        _poseLine = null;
        _poseCategory = null;
        _poseAngle = null;
      } else if (_isPortrait) {
        _portraitSection = null;
        _portraitHairLength = null;
        _portraitHairStyle = null;
        _popularOnly = false;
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
        render: _poseRender,
        line: _poseLine,
        category: _poseCategory,
        angle: _poseAngle,
      );
    } else if (_isPortrait) {
      widget.controller.applyPortraitFilter(
        section: _portraitSection,
        hairLength: _portraitHairLength,
        hairStyle: _portraitHairStyle,
        popularOnly: _popularOnly,
      );
    } else {
      widget.controller.applyOutfitFilter(
        gender: _outfitGender,
        categories: _outfitCategories,
      );
    }
    widget.onClose();
  }

  String _optionLabel(LibraryFilterOption option) {
    final isEnglish = Get.locale?.languageCode == 'en';
    final label = isEnglish ? option.labelEn : option.labelZh;
    return '$label (${option.count})';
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

class _ChoiceWrap extends StatelessWidget {
  const _ChoiceWrap({
    required this.options,
    required this.selectedValue,
    required this.keyPrefix,
    required this.onPressed,
  });

  final List<LibraryFilterOption> options;
  final String? selectedValue;
  final String keyPrefix;
  final ValueChanged<String?> onPressed;

  @override
  Widget build(BuildContext context) {
    final isEnglish = Get.locale?.languageCode == 'en';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          _FilterChoiceButton(
            key: ValueKey('$keyPrefix-${option.value ?? 'all'}'),
            label:
                '${isEnglish ? option.labelEn : option.labelZh} (${option.count})',
            selected: selectedValue == option.value,
            isAdult: option.isAdult,
            onPressed: () => onPressed(option.value),
          ),
      ],
    );
  }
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
                    Size.fromHeight(38),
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
                child: Text(
                  options[index].$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
    this.isAdult = false,
    super.key,
  });

  final String label;
  final bool selected;
  final bool isAdult;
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
    child: Text(isAdult ? '$label · 18+' : label, maxLines: 1),
  );
}
