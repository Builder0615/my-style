import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_selection.dart';

part 'model_routing_preferences.freezed.dart';
part 'model_routing_preferences.g.dart';

@freezed
abstract class ModelRoutingPreferences with _$ModelRoutingPreferences {
  const factory ModelRoutingPreferences({
    ModelSelection? defaultTextModel,
    ModelSelection? defaultImageModel,
    @Default(false) bool optimizePromptWithTextModel,
  }) = _ModelRoutingPreferences;

  factory ModelRoutingPreferences.fromJson(Map<String, Object?> json) =>
      _$ModelRoutingPreferencesFromJson(json);
}
