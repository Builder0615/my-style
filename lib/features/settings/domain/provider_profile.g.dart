// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProviderProfile _$ProviderProfileFromJson(
  Map<String, dynamic> json,
) => _ProviderProfile(
  id: json['id'] as String,
  providerId: json['providerId'] as String,
  name: json['name'] as String,
  baseUrl: json['baseUrl'] as String,
  protocol: json['protocol'] as String,
  model: json['model'] as String,
  hasApiKey: json['hasApiKey'] as bool,
  region: json['region'] as String? ?? '',
  isCustom: json['isCustom'] as bool? ?? false,
  supportsImageGeneration: json['supportsImageGeneration'] as bool? ?? false,
  modelCapabilities:
      (json['modelCapabilities'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$ProviderModelCapabilityEnumMap, e))
          .toList() ??
      const <ProviderModelCapability>[],
  enabledModels:
      (json['enabledModels'] as List<dynamic>?)
          ?.map((e) => ProviderModelConfig.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProviderModelConfig>[],
);

Map<String, dynamic> _$ProviderProfileToJson(_ProviderProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'providerId': instance.providerId,
      'name': instance.name,
      'baseUrl': instance.baseUrl,
      'protocol': instance.protocol,
      'model': instance.model,
      'hasApiKey': instance.hasApiKey,
      'region': instance.region,
      'isCustom': instance.isCustom,
      'supportsImageGeneration': instance.supportsImageGeneration,
      'modelCapabilities': instance.modelCapabilities
          .map((e) => _$ProviderModelCapabilityEnumMap[e]!)
          .toList(),
      'enabledModels': instance.enabledModels,
    };

const _$ProviderModelCapabilityEnumMap = {
  ProviderModelCapability.text: 'text',
  ProviderModelCapability.image: 'image',
  ProviderModelCapability.video: 'video',
};
