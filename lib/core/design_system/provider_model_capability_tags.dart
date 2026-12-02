import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../features/settings/domain/provider_model.dart';

class ProviderModelCapabilityTags extends StatelessWidget {
  const ProviderModelCapabilityTags({
    required this.capabilities,
    this.inputCapabilities = const {},
    this.enabled = true,
    super.key,
  });

  final Iterable<ProviderModelCapability> capabilities;
  final Iterable<ProviderModelInputCapability> inputCapabilities;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final values = capabilities.toSet();
    final inputs = inputCapabilities.toSet();
    final ordered = ProviderModelCapability.values
        .where(values.contains)
        .toList(growable: false);
    final showsImageInput = inputs.contains(ProviderModelInputCapability.image);
    if (ordered.isEmpty && !showsImageInput) {
      return TTag(
        'provider_model_capability_unknown'.tr,
        colorPreset: TTagColorPreset.defaultTheme,
        variant: TTagVariant.light,
        size: TTagSize.small,
        shape: TTagShape.round,
        enabled: enabled,
        needCloseIcon: false,
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final capability in ordered)
          TTag(
            _labelKey(capability).tr,
            colorPreset: _colorPreset(capability),
            variant: TTagVariant.light,
            size: TTagSize.small,
            shape: TTagShape.round,
            enabled: enabled,
            needCloseIcon: false,
          ),
        if (showsImageInput)
          TTag(
            'provider_model_capability_vision'.tr,
            colorPreset: TTagColorPreset.success,
            variant: TTagVariant.light,
            size: TTagSize.small,
            shape: TTagShape.round,
            enabled: enabled,
            needCloseIcon: false,
          ),
      ],
    );
  }

  String _labelKey(ProviderModelCapability capability) => switch (capability) {
    ProviderModelCapability.text => 'provider_model_capability_text',
    ProviderModelCapability.image => 'provider_model_capability_image',
    ProviderModelCapability.video => 'provider_model_capability_video',
  };

  TTagColorPreset _colorPreset(ProviderModelCapability capability) =>
      switch (capability) {
        ProviderModelCapability.text => TTagColorPreset.defaultTheme,
        ProviderModelCapability.image => TTagColorPreset.primary,
        ProviderModelCapability.video => TTagColorPreset.warning,
      };
}
