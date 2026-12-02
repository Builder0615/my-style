// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_model_catalog_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProviderModelCatalogDto _$ProviderModelCatalogDtoFromJson(
  Map<String, dynamic> json,
) => _ProviderModelCatalogDto(
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => ProviderModelDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProviderModelDto>[],
  models:
      (json['models'] as List<dynamic>?)
          ?.map((e) => ProviderModelDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProviderModelDto>[],
  nextPageToken: json['nextPageToken'] as String?,
);

Map<String, dynamic> _$ProviderModelCatalogDtoToJson(
  _ProviderModelCatalogDto instance,
) => <String, dynamic>{
  'data': instance.data,
  'models': instance.models,
  'nextPageToken': instance.nextPageToken,
};

_ProviderModelDto _$ProviderModelDtoFromJson(Map<String, dynamic> json) =>
    _ProviderModelDto(
      id: json['id'] as String?,
      name: json['name'] as String?,
      type: json['type'] as String?,
      displayName: json['displayName'] as String?,
      providerDisplayName: json['display_name'] as String?,
      supportedGenerationMethods:
          (json['supportedGenerationMethods'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      outputModalities:
          (json['output_modalities'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      architecture: json['architecture'] == null
          ? null
          : ProviderModelArchitectureDto.fromJson(
              json['architecture'] as Map<String, dynamic>,
            ),
      modalities: json['modalities'] == null
          ? null
          : ProviderModelModalitiesDto.fromJson(
              json['modalities'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ProviderModelDtoToJson(_ProviderModelDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': instance.type,
      'displayName': instance.displayName,
      'display_name': instance.providerDisplayName,
      'supportedGenerationMethods': instance.supportedGenerationMethods,
      'output_modalities': instance.outputModalities,
      'architecture': instance.architecture,
      'modalities': instance.modalities,
    };

_ProviderModelModalitiesDto _$ProviderModelModalitiesDtoFromJson(
  Map<String, dynamic> json,
) => _ProviderModelModalitiesDto(
  input:
      (json['input'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  output:
      (json['output'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$ProviderModelModalitiesDtoToJson(
  _ProviderModelModalitiesDto instance,
) => <String, dynamic>{'input': instance.input, 'output': instance.output};

_ProviderModelArchitectureDto _$ProviderModelArchitectureDtoFromJson(
  Map<String, dynamic> json,
) => _ProviderModelArchitectureDto(
  inputModalities:
      (json['input_modalities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  outputModalities:
      (json['output_modalities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$ProviderModelArchitectureDtoToJson(
  _ProviderModelArchitectureDto instance,
) => <String, dynamic>{
  'input_modalities': instance.inputModalities,
  'output_modalities': instance.outputModalities,
};
