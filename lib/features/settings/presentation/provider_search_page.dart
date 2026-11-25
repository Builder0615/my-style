import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/app/routes/app_routes.dart';
import '../../../core/design_system/motion_tokens.dart';
import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../core/design_system/posewear_search_field.dart';
import '../../../data/providers/provider_catalog.dart';
import '../controllers/provider_settings_controller.dart';
import 'provider_preset_tile.dart';

class ProviderSearchPage extends StatefulWidget {
  const ProviderSearchPage({super.key});

  static const heroTag = 'provider-search-field';

  @override
  State<ProviderSearchPage> createState() => _ProviderSearchPageState();
}

class _ProviderSearchPageState extends State<ProviderSearchPage> {
  final _focusNode = FocusNode();
  final _controller = Get.find<ProviderSettingsController>();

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
        controller: _controller.providerSearchController,
        focusNode: _focusNode,
        heroTag: ProviderSearchPage.heroTag,
        heroEnabled: !MotionTokens.shouldReduce(context),
        hintText: 'provider_search_hint'.tr,
        suffix: Obx(
          () => _controller.providerSearchText.value.isEmpty
              ? const SizedBox.shrink()
              : PoseWearIconButton(
                  asset: Assets.icons.close,
                  semanticLabel: 'search_clear'.tr,
                  onPressed: () => _controller.updateProviderSearch(''),
                  color: context.tTheme.textColorSecondary,
                ),
        ),
        onChanged: _controller.updateProviderSearch,
      ),
    ),
    body: Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Obx(() {
        final providers = _controller.filteredPresets
            .where((preset) => preset.id != 'openai-compatible')
            .toList(growable: false);
        if (providers.isEmpty) {
          return Center(
            child: Text(
              'provider_search_no_results'.tr,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.tTheme.textColorSecondary),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          itemCount: providers.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => ProviderPresetTile(
            preset: providers[index],
            onTap: () => unawaited(_addProvider(context, providers[index])),
          ),
        );
      }),
    ),
  );

  Future<void> _addProvider(BuildContext context, ProviderPreset preset) async {
    try {
      final result = await _controller.addPreset(preset);
      if (!mounted || !context.mounted) return;
      if (!result.wasAdded) {
        TToast.showText('provider_already_added'.tr, context: context);
      }
      await Get.toNamed<void>(
        AppRoutes.providerEdit,
        arguments: result.profile.id,
      );
    } catch (_) {
      if (mounted && context.mounted) {
        TToast.showText('provider_add_error'.tr, context: context);
      }
    }
  }
}
