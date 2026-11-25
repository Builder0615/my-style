enum ProviderModelCapability { text, image, video }

class ProviderModel {
  const ProviderModel({
    required this.id,
    required this.name,
    required this.capabilities,
  });

  final String id;
  final String name;
  final Set<ProviderModelCapability> capabilities;

  bool get supportsImageGeneration =>
      capabilities.contains(ProviderModelCapability.image);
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
