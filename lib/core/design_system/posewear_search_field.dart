import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'posewear_icons.dart';

/// Compact TDesign search input sized for a mobile AppBar title slot.
///
/// TInput uses 16 dp of vertical padding by default. The fixed 48 dp suffix
/// slot gives the editor a full-height row, so zero padding centers it without
/// clipping and keeps the clear target stable while typing. Only the 20 dp
/// search glyph participates in the route Hero transition so the input itself
/// receives its final AppBar width on the destination route's first frame.
class PoseWearSearchField extends StatelessWidget {
  const PoseWearSearchField({
    required this.controller,
    required this.focusNode,
    required this.heroTag,
    required this.hintText,
    required this.suffix,
    required this.onChanged,
    this.heroEnabled = true,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String heroTag;
  final String hintText;
  final Widget suffix;
  final ValueChanged<String> onChanged;
  final bool heroEnabled;

  @override
  Widget build(BuildContext context) {
    final searchGlyph = PoseWearGlyph(
      Assets.icons.search,
      color: context.tTheme.textColorSecondary,
    );
    final field = Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: focusNode,
        builder: (context, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: context.tTheme.bgColorContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: focusNode.hasFocus
                  ? context.tTheme.brandColor
                  : context.tTheme.componentStroke,
              width: focusNode.hasFocus ? 1.5 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              key: const ValueKey('posewear-search-field-shell'),
              height: 48,
              child: Theme(
                data: _compactInputTheme(context),
                child: TInput(
                  controller: controller,
                  focusNode: focusNode,
                  borderless: true,
                  clearButtonMode: TInputClearButtonMode.never,
                  hintText: hintText,
                  inputAction: TextInputAction.search,
                  prefix: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: heroEnabled
                        ? Hero(
                            key: const ValueKey(
                              'posewear-search-field-hero-icon',
                            ),
                            tag: heroTag,
                            child: searchGlyph,
                          )
                        : searchGlyph,
                  ),
                  suffix: SizedBox.square(dimension: 48, child: suffix),
                  onChanged: onChanged,
                  onSubmitted: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return field;
  }

  ThemeData _compactInputTheme(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme =
        (theme.extension<TInputThemeData>() ?? const TInputThemeData())
            .copyWith(contentPadding: EdgeInsets.zero);
    return theme.copyWith(
      extensions: [
        ...theme.extensions.values.where((extension) {
          return extension is! TInputThemeData;
        }),
        inputTheme,
      ],
    );
  }
}
