import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_model.freezed.dart';
part 'provider_model.g.dart';

enum ProviderModelCapability { text, image, video }

enum ProviderModelInputCapability { text, image }

class ProviderModel {
  const ProviderModel({
    required this.id,
    required this.name,
    required this.capabilities,
    this.inputCapabilities = const {},
  });

  final String id;
  final String name;
  final Set<ProviderModelCapability> capabilities;
  final Set<ProviderModelInputCapability> inputCapabilities;

  bool get supportsTextGeneration =>
      capabilities.contains(ProviderModelCapability.text);

  bool get supportsImageGeneration =>
      capabilities.contains(ProviderModelCapability.image);

  bool get supportsImageInput =>
      inputCapabilities.contains(ProviderModelInputCapability.image);

  ProviderModelConfig toConfig() => ProviderModelConfig(
    id: id,
    name: name,
    capabilities: capabilities,
    inputCapabilities: inputCapabilities,
  );
}

@freezed
abstract class ProviderModelConfig with _$ProviderModelConfig {
  const ProviderModelConfig._();

  const factory ProviderModelConfig({
    required String id,
    required String name,
    @Default(<ProviderModelCapability>{})
    Set<ProviderModelCapability> capabilities,
    @Default(<ProviderModelInputCapability>{})
    Set<ProviderModelInputCapability> inputCapabilities,
  }) = _ProviderModelConfig;

  factory ProviderModelConfig.fromJson(Map<String, Object?> json) =>
      _$ProviderModelConfigFromJson(json);

  bool get supportsTextGeneration =>
      capabilities.contains(ProviderModelCapability.text);

  bool get supportsImageGeneration =>
      capabilities.contains(ProviderModelCapability.image);

  bool get supportsImageInput =>
      inputCapabilities.contains(ProviderModelInputCapability.image);

  ProviderModel toProviderModel() => ProviderModel(
    id: id,
    name: name,
    capabilities: capabilities,
    inputCapabilities: inputCapabilities,
  );

  static ProviderModelConfig inferred({
    required String providerId,
    required String id,
    String? name,
    Set<ProviderModelCapability> capabilities = const {},
  }) {
    final normalizedId = id.trim().toLowerCase();
    final inferredCapabilities = <ProviderModelCapability>{...capabilities};
    if (inferredCapabilities.isEmpty) {
      if (_looksLikeImageModel(normalizedId)) {
        inferredCapabilities.add(ProviderModelCapability.image);
      } else {
        inferredCapabilities.add(ProviderModelCapability.text);
      }
    }
    return ProviderModelConfig(
      id: id.trim(),
      name: (name?.trim().isNotEmpty ?? false) ? name!.trim() : id.trim(),
      capabilities: Set<ProviderModelCapability>.unmodifiable(
        inferredCapabilities,
      ),
      inputCapabilities: Set<ProviderModelInputCapability>.unmodifiable({
        ProviderModelInputCapability.text,
        if (_supportsVerifiedImageInput(providerId, normalizedId))
          ProviderModelInputCapability.image,
      }),
    );
  }

  static bool _looksLikeImageModel(String id) =>
      id.contains('image') ||
      id.contains('imagen') ||
      id.contains('seedream') ||
      id.contains('dall-e') ||
      id.contains('flux') ||
      id.contains('stable-diffusion') ||
      id == 'core';

  static bool _supportsVerifiedImageInput(String providerId, String id) {
    if (id.contains('gpt-4o') ||
        id.contains('gpt-4.1') ||
        id.startsWith('o1') ||
        id.startsWith('o3') ||
        id.startsWith('o4') ||
        id.startsWith('gpt-5') ||
        id.startsWith('claude-3') ||
        id.startsWith('claude-4') ||
        id.startsWith('gemini-') ||
        id.startsWith('deepseek-v4') ||
        id.startsWith('qwen2.5-vl') ||
        id.startsWith('qwen3-vl') ||
        id.contains('-vl') ||
        id.contains('vision')) {
      return true;
    }
    return providerId == 'ocr' && id.isNotEmpty;
  }
}

enum ProviderModelCatalogFailure {
  unsupported,
  missingCredential,
  unauthorized,
  network,
  invalidResponse,
  request,
}

class ProviderModelCatalogException implements Exception {
  const ProviderModelCatalogException(this.failure);

  final ProviderModelCatalogFailure failure;
}

abstract interface class ProviderModelCatalogRepository {
  Future<List<ProviderModel>> fetchModels({
    required String providerId,
    required String baseUrl,
    required String apiKey,
  });
}
