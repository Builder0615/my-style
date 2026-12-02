// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProviderModelConfig _$ProviderModelConfigFromJson(Map<String, dynamic> json) =>
    _ProviderModelConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      capabilities:
          (json['capabilities'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$ProviderModelCapabilityEnumMap, e))
              .toSet() ??
          const <ProviderModelCapability>{},
      inputCapabilities:
          (json['inputCapabilities'] as List<dynamic>?)
              ?.map(
                (e) => $enumDecode(_$ProviderModelInputCapabilityEnumMap, e),
              )
              .toSet() ??
          const <ProviderModelInputCapability>{},
    );

Map<String, dynamic> _$ProviderModelConfigToJson(
  _ProviderModelConfig instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'capabilities': instance.capabilities
      .map((e) => _$ProviderModelCapabilityEnumMap[e]!)
      .toList(),
  'inputCapabilities': instance.inputCapabilities
      .map((e) => _$ProviderModelInputCapabilityEnumMap[e]!)
      .toList(),
};

const _$ProviderModelCapabilityEnumMap = {
  ProviderModelCapability.text: 'text',
  ProviderModelCapability.image: 'image',
  ProviderModelCapability.video: 'video',
};

const _$ProviderModelInputCapabilityEnumMap = {
  ProviderModelInputCapability.text: 'text',
  ProviderModelInputCapability.image: 'image',
};
