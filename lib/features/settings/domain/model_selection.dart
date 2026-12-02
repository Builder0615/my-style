import 'package:freezed_annotation/freezed_annotation.dart';

import 'provider_model.dart';
import 'provider_profile.dart';

part 'model_selection.freezed.dart';
part 'model_selection.g.dart';

@freezed
abstract class ModelSelection with _$ModelSelection {
  const factory ModelSelection({
    required String profileId,
    required String modelId,
  }) = _ModelSelection;

  factory ModelSelection.fromJson(Map<String, Object?> json) =>
      _$ModelSelectionFromJson(json);
}

class ProviderModelTarget {
  const ProviderModelTarget({required this.profile, required this.model});

  final ProviderProfile profile;
  final ProviderModelConfig model;

  ModelSelection get selection =>
      ModelSelection(profileId: profile.id, modelId: model.id);

  ProviderProfile get generationProfile => profile.copyWith(
    model: model.id,
    modelCapabilities: model.capabilities.toList(growable: false),
    supportsImageGeneration:
        profile.supportsImageGeneration && model.supportsImageGeneration,
  );

  bool get supportsImageGeneration =>
      profile.supportsImageGeneration && model.supportsImageGeneration;

  bool get supportsTextGeneration => model.supportsTextGeneration;

  bool get supportsImageInput => model.supportsImageInput;
}
