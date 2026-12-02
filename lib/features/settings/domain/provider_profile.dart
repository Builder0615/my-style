import 'package:freezed_annotation/freezed_annotation.dart';

import 'provider_model.dart';

part 'provider_profile.freezed.dart';
part 'provider_profile.g.dart';

@freezed
abstract class ProviderProfile with _$ProviderProfile {
  const ProviderProfile._();

  const factory ProviderProfile({
    required String id,
    required String providerId,
    required String name,
    required String baseUrl,
    required String protocol,
    required String model,
    required bool hasApiKey,
    @Default('') String region,
    @Default(false) bool isCustom,
    @Default(false) bool supportsImageGeneration,
    @Default(<ProviderModelCapability>[])
    List<ProviderModelCapability> modelCapabilities,
    @Default(<ProviderModelConfig>[]) List<ProviderModelConfig> enabledModels,
  }) = _ProviderProfile;

  factory ProviderProfile.fromJson(Map<String, Object?> json) =>
      _$ProviderProfileFromJson(_withLegacyDefaults(json));

  bool get hasRequiredConfiguration =>
      hasApiKey && effectiveEnabledModels.isNotEmpty && _isValidEndpoint;

  bool get modelSupportsImageGeneration =>
      modelCapabilities.contains(ProviderModelCapability.image);

  List<ProviderModelCapability> get effectiveModelCapabilities {
    if (modelCapabilities.isNotEmpty) return modelCapabilities;
    if (providerId == 'opencode-go') {
      return const [ProviderModelCapability.text];
    }
    return supportsImageGeneration
        ? const [ProviderModelCapability.image]
        : const [];
  }

  List<ProviderModelConfig> get effectiveEnabledModels {
    if (enabledModels.isNotEmpty) return enabledModels;
    if (model.trim().isEmpty) return const [];
    return [
      ProviderModelConfig.inferred(
        providerId: providerId,
        id: model,
        capabilities: Set<ProviderModelCapability>.from(
          effectiveModelCapabilities,
        ),
      ),
    ];
  }

  bool get hasEnabledImageModel =>
      effectiveEnabledModels.any((item) => item.supportsImageGeneration);

  bool get hasEnabledTextModel =>
      effectiveEnabledModels.any((item) => item.supportsTextGeneration);

  bool get hasVisionTextModel => effectiveEnabledModels.any(
    (item) => item.supportsTextGeneration && item.supportsImageInput,
  );

  bool get isReady =>
      supportsImageGeneration &&
      hasRequiredConfiguration &&
      hasEnabledImageModel;

  bool get _isValidEndpoint {
    final uri = Uri.tryParse(baseUrl.trim());
    return uri != null &&
        uri.hasScheme &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment;
  }

  static Map<String, Object?> _withLegacyDefaults(Map<String, Object?> json) =>
      {
        ...json,
        if (!json.containsKey('supportsImageGeneration'))
          'supportsImageGeneration': _legacyVerifiedProviderIds.contains(
            json['providerId'],
          ),
        if (!json.containsKey('enabledModels')) 'enabledModels': const [],
      };

  static const _legacyVerifiedProviderIds = {
    'openai-images',
    'google-gemini',
    'volcengine-seedream',
    'aliyun-qwen-image',
    'stability-ai',
    'agnes-ai',
    'openai-compatible',
  };
}
