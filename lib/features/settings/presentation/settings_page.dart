import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/app/theme_controller.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../controllers/provider_settings_controller.dart';

class SettingsPage extends GetView<ProviderSettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    final viewPadding = MediaQuery.viewPaddingOf(context);
    return CustomScrollView(
      key: const ValueKey('settings-page-scroll'),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, viewPadding.top + 6, 20, 14),
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'settings_title'.tr,
                  key: const ValueKey('settings-page-title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 9),
          sliver: SliverToBoxAdapter(
            child: _SectionTitle('settings_personalization'.tr),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: _SettingsGroup(
              children: [
                Obx(
                  () => _SettingsEntry(
                    key: const ValueKey('settings-theme-entry'),
                    icon: Assets.icons.themeMode,
                    title: 'settings_theme'.tr,
                    value: _themeModeLabel(theme.themeMode.value),
                    onTap: () => _showThemeSheet(context, theme),
                  ),
                ),
                Obx(
                  () => _SettingsEntry(
                    key: const ValueKey('settings-language-entry'),
                    icon: Assets.icons.language,
                    title: 'settings_language'.tr,
                    value: theme.locale.value.languageCode == 'en'
                        ? 'language_en'.tr
                        : 'language_zh'.tr,
                    onTap: () => _showLanguageSheet(context, theme),
                  ),
                ),
                Obx(
                  () => _SettingsEntry(
                    key: const ValueKey('settings-ai-entry'),
                    icon: Assets.icons.aiSupport,
                    title: 'settings_ai_support'.tr,
                    value: _aiSummary(),
                    onTap: () => Get.toNamed<void>(AppRoutes.settingsAi),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 9),
          sliver: SliverToBoxAdapter(child: _SectionTitle('settings_app'.tr)),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: _SettingsGroup(
              children: [
                _SettingsEntry(
                  key: const ValueKey('settings-privacy-entry'),
                  icon: Assets.icons.shield,
                  title: 'settings_privacy_data'.tr,
                  subtitle: 'settings_privacy_summary'.tr,
                  onTap: () => _showPrivacyDialog(context),
                ),
                _SettingsEntry(
                  key: const ValueKey('settings-about-entry'),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: const PoseWearBrandMark(size: 38),
                  ),
                  title: 'settings_about'.tr,
                  subtitle: 'settings_about_summary'.tr,
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 92 + viewPadding.bottom)),
      ],
    );
  }

  String _aiSummary() {
    final total = controller.profiles.length;
    if (total == 0) return 'settings_ai_summary_empty'.tr;
    final ready = controller.profiles
        .where((profile) => profile.isReady)
        .length;
    if (ready == total) {
      return 'settings_ai_summary_ready'.trParams({'count': '$total'});
    }
    return 'settings_ai_summary_partial'.trParams({
      'ready': '$ready',
      'total': '$total',
    });
  }

  void _showThemeSheet(BuildContext context, ThemeController theme) {
    final current = _themeChoice(theme.themeMode.value);
    _showSelectionSheet<_ThemeChoice>(
      context,
      panelKey: const ValueKey('settings-theme-sheet'),
      title: 'settings_theme'.tr,
      subtitle: 'settings_theme_sheet_hint'.tr,
      options: [
        for (final choice in _ThemeChoice.values)
          _SettingsSheetOption(
            value: choice,
            label: _themeChoiceLabel(choice),
            icon: _themePreviewIcon(choice),
            itemKey: ValueKey('theme-option-${choice.name}'),
          ),
      ],
      selected: current,
      onSelected: (choice) => unawaited(theme.setThemeMode(choice.themeMode)),
      cancelStyle: _SettingsSheetCancelStyle.plain,
      cancelKey: const ValueKey('theme-sheet-cancel'),
    );
  }

  void _showLanguageSheet(BuildContext context, ThemeController theme) {
    final currentLanguage = theme.locale.value.languageCode;
    final current = currentLanguage == 'en'
        ? _LanguageChoice.en
        : _LanguageChoice.zhHans;
    _showSelectionSheet<_LanguageChoice>(
      context,
      panelKey: const ValueKey('settings-language-sheet'),
      headerIcon: Assets.icons.language,
      title: 'settings_language'.tr,
      subtitle: 'settings_language_sheet_hint'.tr,
      options: [
        for (final choice in _LanguageChoice.values)
          _SettingsSheetOption(
            value: choice,
            label: choice == _LanguageChoice.zhHans
                ? 'language_zh'.tr
                : 'language_en'.tr,
            subtitle: choice == _LanguageChoice.zhHans
                ? 'settings_language_zh_hint'.tr
                : 'settings_language_en_hint'.tr,
            itemKey: ValueKey('language-option-${choice.name}'),
          ),
      ],
      selected: current,
      onSelected: (choice) => unawaited(theme.setLocale(choice.locale)),
      cancelStyle: _SettingsSheetCancelStyle.filled,
      cancelKey: const ValueKey('language-sheet-cancel'),
    );
  }

  void _showSelectionSheet<T>(
    BuildContext context, {
    required Key panelKey,
    required String title,
    required String subtitle,
    required List<_SettingsSheetOption<T>> options,
    required T selected,
    required ValueChanged<T> onSelected,
    required _SettingsSheetCancelStyle cancelStyle,
    required Key cancelKey,
    AssetGenImage? headerIcon,
  }) {
    final height = (headerIcon == null ? 420.0 : 390.0).clamp(
      0.0,
      MediaQuery.sizeOf(context).height * 0.64,
    );
    TPopup.show(
      context,
      options: TPopupOptions.bottom(
        height: height.toDouble(),
        radius: 28,
        backgroundColor: context.tTheme.bgColorContainer,
        useSafeArea: false,
        overlay: const TPopupOverlayConfig(
          showOverlay: true,
          closeOnClick: true,
        ),
        child: _SettingsSelectionSheet<T>(
          panelKey: panelKey,
          title: title,
          subtitle: subtitle,
          headerIcon: headerIcon,
          options: options,
          selected: selected,
          cancelStyle: cancelStyle,
          cancelKey: cancelKey,
          onSelected: onSelected,
        ),
      ),
    );
  }

  Future<void> _showPrivacyDialog(BuildContext context) => TDialog.show<void>(
    context,
    dialog: TDialog(
      title: Text('settings_privacy_title'.tr),
      content: Text('settings_privacy_body'.tr),
      actions: [
        TDialogAction(
          child: Text('common_got_it'.tr),
          role: TDialogActionRole.primary,
        ),
      ],
    ),
  );

  Future<void> _showAboutDialog(BuildContext context) => TDialog.show<void>(
    context,
    dialog: TDialog(
      title: Text('settings_about'.tr),
      content: Column(
        key: const ValueKey('settings-about-dialog'),
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: const PoseWearBrandMark(size: 68),
          ),
          const SizedBox(height: 14),
          Text(
            'My Style',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'settings_about_body'.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.tTheme.textColorSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
      actions: [
        TDialogAction(
          child: Text('common_got_it'.tr),
          role: TDialogActionRole.primary,
        ),
      ],
    ),
  );
}

String _themeModeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'theme_light'.tr,
  ThemeMode.dark => 'theme_dark'.tr,
  ThemeMode.system => 'theme_system'.tr,
};

enum _ThemeChoice {
  system(ThemeMode.system),
  light(ThemeMode.light),
  dark(ThemeMode.dark);

  const _ThemeChoice(this.themeMode);

  final ThemeMode themeMode;
}

_ThemeChoice _themeChoice(ThemeMode mode) => switch (mode) {
  ThemeMode.light => _ThemeChoice.light,
  ThemeMode.dark => _ThemeChoice.dark,
  ThemeMode.system => _ThemeChoice.system,
};

String _themeChoiceLabel(_ThemeChoice choice) => switch (choice) {
  _ThemeChoice.system => 'theme_system'.tr,
  _ThemeChoice.light => 'theme_light'.tr,
  _ThemeChoice.dark => 'theme_dark'.tr,
};

enum _LanguageChoice {
  zhHans(Locale('zh', 'CN')),
  en(Locale('en', 'US'));

  const _LanguageChoice(this.locale);

  final Locale locale;
}

AssetGenImage _themePreviewIcon(_ThemeChoice choice) => switch (choice) {
  _ThemeChoice.system => Assets.icons.themePreviewSystem,
  _ThemeChoice.light => Assets.icons.themePreviewLight,
  _ThemeChoice.dark => Assets.icons.themePreviewDark,
};

enum _SettingsSheetCancelStyle { plain, filled }

class _SettingsSheetOption<T> {
  const _SettingsSheetOption({
    required this.value,
    required this.label,
    required this.itemKey,
    this.subtitle,
    this.icon,
  });

  final T value;
  final String label;
  final String? subtitle;
  final AssetGenImage? icon;
  final Key itemKey;
}

class _SettingsSelectionSheet<T> extends StatelessWidget {
  const _SettingsSelectionSheet({
    required this.panelKey,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selected,
    required this.cancelStyle,
    required this.cancelKey,
    required this.onSelected,
    this.headerIcon,
  });

  final Key panelKey;
  final String title;
  final String subtitle;
  final AssetGenImage? headerIcon;
  final List<_SettingsSheetOption<T>> options;
  final T selected;
  final _SettingsSheetCancelStyle cancelStyle;
  final Key cancelKey;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Material(
      key: panelKey,
      color: Colors.transparent,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 10 + bottomInset),
        children: [
          _buildHeader(context),
          const SizedBox(height: 12),
          for (var index = 0; index < options.length; index++) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: TDivider(),
              ),
            _buildOption(context, options[index]),
          ],
          if (cancelStyle == _SettingsSheetCancelStyle.plain)
            const Padding(padding: EdgeInsets.only(top: 4), child: TDivider())
          else
            const SizedBox(height: 12),
          _buildCancel(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final icon = headerIcon;
    if (icon == null) {
      return Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.tTheme.textColorSecondary),
          ),
        ],
      );
    }
    return Row(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: context.tTheme.brandColorLight.withValues(alpha: .58),
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: PoseWearGlyph(
            icon,
            size: 34,
            color: context.tTheme.brandColor,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.tTheme.textColorSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOption(BuildContext context, _SettingsSheetOption<T> option) {
    final isSelected = option.value == selected;
    final semanticValue = option.subtitle;
    return Semantics(
      button: true,
      selected: isSelected,
      label: [option.label, ?semanticValue].join(', '),
      excludeSemantics: true,
      child: TButton(
        key: option.itemKey,
        size: TButtonSize.large,
        variant: TButtonVariant.text,
        colorPreset: TButtonColorPreset.defaultTheme,
        onPressed: () {
          onSelected(option.value);
          Navigator.maybePop(context);
        },
        style: ButtonStyle(
          alignment: Alignment.centerLeft,
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(76)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 2, vertical: 10),
          ),
          shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          overlayColor: WidgetStatePropertyAll(
            context.tTheme.bgColorSecondaryContainer,
          ),
        ),
        child: Row(
          children: [
            if (option.icon case final icon?) ...[
              SizedBox.square(
                dimension: 52,
                child: Center(child: PoseWearArtwork(asset: icon, size: 48)),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (option.subtitle case final subtitle?) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.tTheme.textColorSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox.square(
              dimension: 24,
              child: isSelected
                  ? PoseWearGlyph(
                      Assets.icons.check,
                      size: 22,
                      color: context.tTheme.brandColor,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancel(BuildContext context) => TButton(
    key: cancelKey,
    size: TButtonSize.large,
    variant: cancelStyle == _SettingsSheetCancelStyle.filled
        ? TButtonVariant.fill
        : TButtonVariant.text,
    colorPreset: cancelStyle == _SettingsSheetCancelStyle.filled
        ? TButtonColorPreset.light
        : TButtonColorPreset.primary,
    onPressed: () => Navigator.maybePop(context),
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(50)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    child: Text('common_cancel'.tr),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
  );
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tTheme.bgColorContainer,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.tTheme.componentStroke),
      ),
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            children[index],
            if (index != children.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 76),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: context.tTheme.componentStroke,
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

class _SettingsEntry extends StatelessWidget {
  const _SettingsEntry({
    required this.title,
    required this.onTap,
    this.icon,
    this.leading,
    this.subtitle,
    this.value,
    super.key,
  }) : assert(icon != null || leading != null);

  final AssetGenImage? icon;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semanticValue = value ?? subtitle;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [title, ?semanticValue].join(', '),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              if (leading != null)
                leading!
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.tTheme.brandColorLight.withValues(
                      alpha: .55,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: PoseWearGlyph(
                      icon!,
                      size: 22,
                      color: context.tTheme.brandColor,
                    ),
                  ),
                ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.tTheme.textColorSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: context.tTheme.textColorSecondary),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              PoseWearGlyph(
                Assets.icons.chevronRight,
                size: 18,
                color: context.tTheme.textColorPlaceholder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
