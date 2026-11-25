import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'posewear_icons.dart';

/// Shared mobile toolbar for secondary pages.
///
/// Scaffold's AppBar applies the top system inset and keeps the leading control
/// at the start edge. Titles are centered by default across Android and iOS.
class PoseWearAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PoseWearAppBar({
    required this.title,
    this.onBack,
    this.actions,
    this.centerTitle = true,
    this.backgroundColor,
    this.toolbarHeight = kToolbarHeight,
    super.key,
  });

  final Widget? title;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;
  final double toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    automaticallyImplyLeading: false,
    leadingWidth: onBack == null ? null : 56,
    leading: onBack == null
        ? null
        : PoseWearIconButton(
            asset: Assets.icons.back,
            semanticLabel: 'common_back'.tr,
            onPressed: onBack!,
            color: context.tTheme.textColorPrimary,
          ),
    title: title,
    centerTitle: centerTitle,
    actions: actions,
    toolbarHeight: toolbarHeight,
    backgroundColor: backgroundColor ?? context.tTheme.bgColorContainer,
    foregroundColor: context.tTheme.textColorPrimary,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      statusBarBrightness: Theme.of(context).brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
  );
}
