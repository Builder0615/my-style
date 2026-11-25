import 'generation_types.dart';
import '../../settings/domain/provider_profile.dart';

abstract interface class ProviderAdapter {
  String get providerId;

  ProviderCapabilities capabilitiesFor(ProviderProfile profile);

  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String apiKey,
    required String prompt,
    required List<SelectedPhoto> photos,
  });
}

class ProviderCapabilities {
  const ProviderCapabilities({
    this.supportsTextToImage = true,
    this.supportsImageToImage = false,
    this.maximumReferenceImages = 0,
  });

  final bool supportsTextToImage;
  final bool supportsImageToImage;
  final int maximumReferenceImages;
}
