import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../controllers/provider_settings_controller.dart';

class CustomProviderPage extends StatefulWidget {
  const CustomProviderPage({super.key});

  @override
  State<CustomProviderPage> createState() => _CustomProviderPageState();
}

class _CustomProviderPageState extends State<CustomProviderPage> {
  final _endpointController = TextEditingController();
  final _modelController = TextEditingController();
  final _apiKeyController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _endpointController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tTheme.bgColorPage,
    appBar: PoseWearAppBar(
      onBack: () => Get.back<void>(),
      title: Text('provider_custom'.tr),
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
          'provider_custom_hint'.tr,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tTheme.textColorSecondary, height: 1.4),
        ),
        const SizedBox(height: 20),
        _Field(
          label: 'provider_endpoint'.tr,
          child: TInput(
            controller: _endpointController,
            clearButtonMode: TInputClearButtonMode.never,
            inputType: TextInputType.url,
            inputAction: TextInputAction.next,
            hintText: 'https://example.com/v1',
          ),
        ),
        const SizedBox(height: 16),
        _Field(
          label: 'provider_api_key'.tr,
          child: TInput(
            controller: _apiKeyController,
            obscureText: true,
            showPasswordToggle: false,
            clearButtonMode: TInputClearButtonMode.never,
            inputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 16),
        _Field(
          label: 'provider_model'.tr,
          child: TInput(
            controller: _modelController,
            clearButtonMode: TInputClearButtonMode.never,
            inputAction: TextInputAction.done,
          ),
        ),
        const SizedBox(height: 14),
        _notice(context),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: TButton(
            size: TButtonSize.large,
            onPressed: _saving ? null : () => _save(context),
            child: Text(
              _saving ? 'provider_saving'.tr : 'provider_add_single'.tr,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _notice(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.tTheme.bgColorSecondaryContainer,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PoseWearGlyph(
          Assets.icons.lock,
          size: 18,
          color: context.tTheme.brandColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'provider_custom_security'.tr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.tTheme.textColorSecondary,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _save(BuildContext context) async {
    final endpoint = _endpointController.text.trim();
    final model = _modelController.text.trim();
    final key = _apiKeyController.text.trim();
    final uri = Uri.tryParse(endpoint);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        model.isEmpty ||
        key.isEmpty) {
      TToast.showText('provider_required'.tr, context: context);
      return;
    }

    setState(() => _saving = true);
    try {
      final settings = Get.find<ProviderSettingsController>();
      final profile = await settings.addCustomEndpoint(endpoint);
      final updated = await settings.saveProfile(
        profile.copyWith(model: model),
        apiKey: key,
      );
      if (!context.mounted) return;
      setState(() => _saving = false);
      if (updated != null) {
        TToast.showText('provider_added_custom'.tr, context: context);
        Get.back<void>();
      }
    } on Object {
      if (!context.mounted) return;
      setState(() => _saving = false);
      TToast.showText('provider_add_error'.tr, context: context);
    }
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      child,
    ],
  );
}
