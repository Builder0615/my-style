import '../../settings/domain/provider_profile.dart';
import 'generation_types.dart';

abstract interface class PromptOptimizationGateway {
  Future<String> optimizePrompt({
    required ProviderProfile textProfile,
    required String basePrompt,
    required List<SelectedPhoto> photos,
    required List<String> photoRoles,
  });
}
