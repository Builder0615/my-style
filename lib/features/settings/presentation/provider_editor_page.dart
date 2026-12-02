import 'dart:async';

import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../../../core/design_system/provider_model_capability_tags.dart';
import '../../../data/providers/provider_profile.dart';
import '../../../data/providers/provider_catalog.dart';
import '../domain/provider_model.dart';
import '../controllers/provider_settings_controller.dart';

class ProviderEditorPage extends StatefulWidget {
  const ProviderEditorPage({required this.profileId, super.key});

  final String profileId;

  @override
  State<ProviderEditorPage> createState() => _ProviderEditorPageState();
}

class _ProviderEditorPageState extends State<ProviderEditorPage> {
  late final ProviderProfile? _profile;
  late final TextEditingController _endpointController;
  late final TextEditingController _manualModelController;
  final _apiKeyController = TextEditingController();
  final _enabledModels = <String, ProviderModelConfig>{};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _profile = Get.find<ProviderSettingsController>().profileById(
      widget.profileId,
    );
    _endpointController = TextEditingController(text: _profile?.baseUrl ?? '');
    _manualModelController = TextEditingController();
    for (final model
        in _profile?.effectiveEnabledModels ?? const <ProviderModelConfig>[]) {
      _enabledModels[model.id] = model;
    }
    final profile = _profile;
    if (profile?.hasApiKey ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_fetchModels(profile!));
      });
    }
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _manualModelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) {
      return Scaffold(
        backgroundColor: context.tTheme.bgColorPage,
        appBar: PoseWearAppBar(
          title: Text('provider_edit'.tr),
          onBack: () => Get.back<void>(),
        ),
        body: Center(child: Text('provider_empty'.tr)),
      );
    }
    final profileName =
        ProviderCatalog.presetById(profile.providerId)?.displayName ??
        (profile.isCustom ? 'provider_custom'.tr : profile.name);
    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: () => Get.back<void>(),
        title: Text('provider_edit'.tr),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          28 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          Text(
            profileName,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            '${'provider_protocol'.tr} · ${profile.protocol}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.tTheme.textColorSecondary),
          ),
          if (!profile.supportsImageGeneration) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.tTheme.bgColorSecondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                (profile.providerId == 'opencode-go'
                        ? 'provider_opencode_go_text_only'
                        : 'provider_image_unverified')
                    .tr,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.tTheme.textColorSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _Field(
            label: 'provider_endpoint'.tr,
            child: TInput(
              controller: _endpointController,
              clearButtonMode: TInputClearButtonMode.never,
              inputType: TextInputType.url,
              inputAction: TextInputAction.next,
            ),
          ),
          if (profile.providerId == 'aliyun-qwen-image') ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'provider_qwen_endpoint_hint'.tr,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.tTheme.textColorSecondary),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _Field(
            label: 'provider_api_key'.tr,
            child: TInput(
              controller: _apiKeyController,
              obscureText: true,
              showPasswordToggle: false,
              clearButtonMode: TInputClearButtonMode.never,
              hintText: profile.hasApiKey
                  ? 'provider_key_saved'.tr
                  : 'provider_key_hint'.tr,
              inputAction: TextInputAction.next,
              onSubmitted: (_) => unawaited(_fetchModels(profile)),
            ),
          ),
          const SizedBox(height: 16),
          _buildModelSection(context, profile),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.tTheme.bgColorSecondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PoseWearGlyph(
                  Assets.icons.info,
                  size: 18,
                  color: context.tTheme.brandColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'provider_key_risk'.tr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.tTheme.textColorSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: TButton(
              size: TButtonSize.large,
              onPressed: _saving ? null : () => _save(context, profile),
              child: Text('provider_save'.tr),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TButton(
              variant: TButtonVariant.text,
              colorPreset: TButtonColorPreset.danger,
              child: Text('provider_delete'.tr),
              onPressed: () => _confirmDelete(context, profile),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelSection(
    BuildContext context,
    ProviderProfile profile,
  ) => _Field(
    label: 'provider_model'.tr,
    labelAction: Obx(() {
      final controller = Get.find<ProviderSettingsController>();
      final loading =
          controller.isFetchingModels.value &&
          controller.modelOptionsProfileId == profile.id;
      final hasOptions = controller.modelOptionsFor(profile.id).isNotEmpty;
      final canManageModels = hasOptions || _enabledModels.isNotEmpty;
      return Wrap(
        spacing: 4,
        children: [
          TButton(
            size: TButtonSize.small,
            variant: TButtonVariant.text,
            onPressed: loading
                ? null
                : canManageModels
                ? () => _showModelOptions(context, profile)
                : () => unawaited(_fetchModels(profile)),
            child: Text(
              loading
                  ? 'provider_model_loading'.tr
                  : canManageModels
                  ? 'provider_model_choose'.tr
                  : 'provider_model_fetch'.tr,
            ),
          ),
          if (hasOptions)
            TButton(
              size: TButtonSize.small,
              variant: TButtonVariant.text,
              onPressed: loading
                  ? null
                  : () => unawaited(_fetchModels(profile)),
              child: Text('provider_model_refresh'.tr),
            ),
        ],
      );
    }),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(() {
          final controller = Get.find<ProviderSettingsController>();
          final loading =
              controller.isFetchingModels.value &&
              controller.modelOptionsProfileId == profile.id;
          final error = controller.modelFetchError.value;
          final options = controller.modelOptionsFor(profile.id);
          final status = loading
              ? 'provider_model_loading_hint'.tr
              : error.isNotEmpty
              ? error.tr
              : options.isNotEmpty
              ? 'provider_model_count'.trParams({'count': '${options.length}'})
              : 'provider_model_manual_hint'.tr;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              status,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: error.isNotEmpty
                    ? context.tTheme.errorColor
                    : context.tTheme.textColorSecondary,
                height: 1.4,
              ),
            ),
          );
        }),
        if (_enabledModels.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.tTheme.bgColorSecondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'provider_model_enabled_empty'.tr,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.tTheme.textColorSecondary),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.tTheme.bgColorSecondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'provider_model_enabled_count'.trParams({
                    'count': '${_enabledModels.length}',
                  }),
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 9),
                for (final model in _enabledModels.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                model.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                model.id,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: context.tTheme.textColorSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: ProviderModelCapabilityTags(
                            capabilities: model.capabilities,
                            inputCapabilities: model.inputCapabilities,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TInput(
                controller: _manualModelController,
                hintText: 'provider_model_manual_id'.tr,
                clearButtonMode: TInputClearButtonMode.never,
                inputAction: TextInputAction.done,
                onSubmitted: (_) => _addManualModel(profile),
              ),
            ),
            const SizedBox(width: 8),
            TButton(
              size: TButtonSize.medium,
              variant: TButtonVariant.outline,
              onPressed: () => _addManualModel(profile),
              child: Text('provider_model_add_manual'.tr),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'provider_model_text_routing_hint'.tr,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.tTheme.textColorSecondary, height: 1.4),
        ),
      ],
    ),
  );

  void _addManualModel(ProviderProfile profile) {
    final id = _manualModelController.text.trim();
    if (id.isEmpty || _enabledModels.containsKey(id)) return;
    final configured = _modelChoicesFor(profile)
        .where((model) => model.id == id);
    final model = configured.isNotEmpty
        ? configured.first.toConfig()
        : ProviderModelConfig.inferred(providerId: profile.providerId, id: id);
    setState(() {
      _enabledModels[id] = model;
      _manualModelController.clear();
    });
  }

  Future<void> _fetchModels(ProviderProfile profile) async {
    final updatedProfile = profile.copyWith(
      baseUrl: _endpointController.text.trim(),
    );
    await Get.find<ProviderSettingsController>().fetchAvailableModels(
      updatedProfile,
      apiKey: _apiKeyController.text,
    );
  }

  void _showModelOptions(BuildContext context, ProviderProfile profile) {
    final options = _modelChoicesFor(profile);
    if (options.isEmpty) return;
    TPopup.show(
      context,
      options: TPopupOptions.bottom(
        height: MediaQuery.sizeOf(context).height * 0.72,
        radius: 24,
        backgroundColor: context.tTheme.bgColorContainer,
        useSafeArea: false,
        overlay: const TPopupOverlayConfig(
          showOverlay: true,
          closeOnClick: true,
        ),
        child: _ProviderModelSelectionPanel(
          options: options,
          initiallySelectedIds: _enabledModels.keys.toSet(),
          onApply: (models) {
            setState(() {
              _enabledModels
                ..clear()
                ..addEntries(
                  models.map((model) => MapEntry(model.id, model.toConfig())),
                );
            });
          },
        ),
      ),
    );
  }

  List<ProviderModel> _modelChoicesFor(ProviderProfile profile) {
    final byId = <String, ProviderModel>{
      for (final model in _enabledModels.values)
        model.id: model.toProviderModel(),
    };
    for (final model in Get.find<ProviderSettingsController>().modelOptionsFor(
      profile.id,
    )) {
      byId[model.id] = model;
    }
    final models = byId.values.toList(growable: false);
    models.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return models;
  }

  Future<void> _save(BuildContext context, ProviderProfile profile) async {
    final endpoint = _endpointController.text.trim();
    final uri = Uri.tryParse(endpoint);
    final key = _apiKeyController.text.trim();
    final enabledModels = _enabledModels.values.toList(growable: false);
    if (uri == null ||
        !uri.hasScheme ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        enabledModels.isEmpty ||
        (key.isEmpty && !profile.hasApiKey)) {
      TToast.showText('provider_required'.tr, context: context);
      return;
    }
    final imageModel = enabledModels.where(
      (model) => model.supportsImageGeneration,
    );
    final primaryModel = imageModel.isNotEmpty
        ? imageModel.first
        : enabledModels.first;
    setState(() => _saving = true);
    final updated = await Get.find<ProviderSettingsController>().saveProfile(
      profile.copyWith(
        baseUrl: endpoint,
        model: primaryModel.id,
        modelCapabilities: primaryModel.capabilities.toList(growable: false),
        enabledModels: enabledModels,
      ),
      apiKey: key,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (updated != null) {
      Get.back<void>();
      if (context.mounted) {
        TToast.showText('provider_saved'.tr, context: context);
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProviderProfile profile,
  ) async {
    final confirmed = await TDialog.show<bool>(
      context,
      dialog: TDialog(
        showCloseButton: false,
        semanticLabel: 'provider_delete'.tr,
        title: Text('provider_delete'.tr),
        content: Text(
          ProviderCatalog.presetById(profile.providerId)?.displayName ??
              (profile.isCustom ? 'provider_custom'.tr : profile.name),
        ),
        actions: [
          TDialogAction(child: Text('common_cancel'.tr), result: false),
          TDialogAction(
            child: Text('provider_delete'.tr),
            role: TDialogActionRole.destructive,
            result: true,
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await Get.find<ProviderSettingsController>().deleteProfile(profile);
    if (!mounted) return;
    Get.back<void>();
    if (context.mounted) {
      TToast.showText('provider_deleted'.tr, context: context);
    }
  }
}

class _ProviderModelSelectionPanel extends StatefulWidget {
  const _ProviderModelSelectionPanel({
    required this.options,
    required this.initiallySelectedIds,
    required this.onApply,
  });

  final List<ProviderModel> options;
  final Set<String> initiallySelectedIds;
  final ValueChanged<List<ProviderModel>> onApply;

  @override
  State<_ProviderModelSelectionPanel> createState() =>
      _ProviderModelSelectionPanelState();
}

class _ProviderModelSelectionPanelState
    extends State<_ProviderModelSelectionPanel> {
  late final Set<String> _selectedIds = {...widget.initiallySelectedIds};

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        14,
        16,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'provider_model_choose'.tr,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'provider_model_enabled_count'.trParams({
                        'count': '${_selectedIds.length}',
                      }),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.tTheme.textColorSecondary),
                    ),
                  ],
                ),
              ),
              TButton(
                size: TButtonSize.small,
                variant: TButtonVariant.text,
                onPressed: () => Navigator.maybePop(context),
                child: Text('common_cancel'.tr),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'provider_model_picker_hint'.tr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.tTheme.textColorSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TButton(
                size: TButtonSize.small,
                variant: TButtonVariant.text,
                onPressed: () {
                  setState(() {
                    _selectedIds
                      ..clear()
                      ..addAll(widget.options.map((model) => model.id));
                  });
                },
                child: Text('provider_model_select_all'.tr),
              ),
              TButton(
                size: TButtonSize.small,
                variant: TButtonVariant.text,
                onPressed: _selectedIds.isEmpty
                    ? null
                    : () => setState(_selectedIds.clear),
                child: Text('provider_model_clear_selection'.tr),
              ),
              const Spacer(),
              Text(
                '${_selectedIds.length} / ${widget.options.length}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: context.tTheme.textColorSecondary),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const TDivider(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 7),
              itemCount: widget.options.length,
              separatorBuilder: (_, _) => const SizedBox(height: 7),
              itemBuilder: (context, index) {
                final model = widget.options[index];
                final selected = _selectedIds.contains(model.id);
                return Semantics(
                  button: true,
                  selected: selected,
                  label: '${model.name}, ${model.id}',
                  child: TButton(
                    key: ValueKey('provider-model-${model.id}'),
                    size: TButtonSize.large,
                    variant: TButtonVariant.text,
                    onPressed: () {
                      setState(() {
                        if (selected) {
                          _selectedIds.remove(model.id);
                        } else {
                          _selectedIds.add(model.id);
                        }
                      });
                    },
                    style: ButtonStyle(
                      alignment: Alignment.centerLeft,
                      minimumSize: const WidgetStatePropertyAll(
                        Size.fromHeight(88),
                      ),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: selected
                                ? context.tTheme.brandColor
                                : context.tTheme.componentStroke,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                      ),
                      backgroundColor: WidgetStatePropertyAll(
                        selected
                            ? context.tTheme.brandColorLight.withValues(
                                alpha: 0.45,
                              )
                            : context.tTheme.bgColorSecondaryContainer
                                  .withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                model.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (selected)
                              TTag(
                                'provider_model_enabled'.tr,
                                icon: null,
                                needCloseIcon: false,
                                variant: TTagVariant.light,
                                colorPreset: TTagColorPreset.success,
                                size: TTagSize.small,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          model.id,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: context.tTheme.textColorSecondary,
                              ),
                        ),
                        const SizedBox(height: 7),
                        ProviderModelCapabilityTags(
                          capabilities: model.capabilities,
                          inputCapabilities: model.inputCapabilities,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TButton(
              size: TButtonSize.large,
              variant: TButtonVariant.fill,
              colorPreset: TButtonColorPreset.primary,
              onPressed: _selectedIds.isEmpty
                  ? null
                  : () {
                      final selectedModels = [
                        for (final model in widget.options)
                          if (_selectedIds.contains(model.id)) model,
                      ];
                      widget.onApply(selectedModels);
                      Navigator.maybePop(context);
                    },
              child: Text('provider_model_apply_selection'.tr),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child, this.labelAction});

  final String label;
  final Widget child;
  final Widget? labelAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          ?labelAction,
        ],
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}
