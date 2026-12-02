// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_routing_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ModelRoutingPreferences _$ModelRoutingPreferencesFromJson(
  Map<String, dynamic> json,
) => _ModelRoutingPreferences(
  defaultTextModel: json['defaultTextModel'] == null
      ? null
      : ModelSelection.fromJson(
          json['defaultTextModel'] as Map<String, dynamic>,
        ),
  defaultImageModel: json['defaultImageModel'] == null
      ? null
      : ModelSelection.fromJson(
          json['defaultImageModel'] as Map<String, dynamic>,
        ),
  optimizePromptWithTextModel:
      json['optimizePromptWithTextModel'] as bool? ?? false,
);

Map<String, dynamic> _$ModelRoutingPreferencesToJson(
  _ModelRoutingPreferences instance,
) => <String, dynamic>{
  'defaultTextModel': instance.defaultTextModel,
  'defaultImageModel': instance.defaultImageModel,
  'optimizePromptWithTextModel': instance.optimizePromptWithTextModel,
};
