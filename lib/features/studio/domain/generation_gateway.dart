import 'generation_types.dart';
import '../../settings/domain/provider_profile.dart';

abstract interface class GenerationGateway {
  int maximumReferenceImagesFor(ProviderProfile profile);

  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String prompt,
    required List<SelectedPhoto> photos,
  });
}
