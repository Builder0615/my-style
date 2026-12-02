import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_model_catalog_dto.freezed.dart';
part 'provider_model_catalog_dto.g.dart';

@freezed
abstract class ProviderModelCatalogDto with _$ProviderModelCatalogDto {
  const factory ProviderModelCatalogDto({
    @Default(<ProviderModelDto>[]) List<ProviderModelDto> data,
    @Default(<ProviderModelDto>[]) List<ProviderModelDto> models,
    String? nextPageToken,
  }) = _ProviderModelCatalogDto;

  factory ProviderModelCatalogDto.fromJson(Map<String, Object?> json) =>
      _$ProviderModelCatalogDtoFromJson(json);
}

@freezed
abstract class ProviderModelDto with _$ProviderModelDto {
  const factory ProviderModelDto({
    String? id,
    String? name,
    String? type,
    String? displayName,
    @JsonKey(name: 'display_name') String? providerDisplayName,
    @JsonKey(name: 'supportedGenerationMethods')
    @Default(<String>[])
    List<String> supportedGenerationMethods,
    @JsonKey(name: 'output_modalities')
    @Default(<String>[])
    List<String> outputModalities,
    ProviderModelArchitectureDto? architecture,
    ProviderModelModalitiesDto? modalities,
  }) = _ProviderModelDto;

  factory ProviderModelDto.fromJson(Map<String, Object?> json) =>
      _$ProviderModelDtoFromJson(json);
}

@freezed
abstract class ProviderModelModalitiesDto with _$ProviderModelModalitiesDto {
  const factory ProviderModelModalitiesDto({
    @Default(<String>[]) List<String> input,
    @Default(<String>[]) List<String> output,
  }) = _ProviderModelModalitiesDto;

  factory ProviderModelModalitiesDto.fromJson(Map<String, Object?> json) =>
      _$ProviderModelModalitiesDtoFromJson(json);
}

@freezed
abstract class ProviderModelArchitectureDto
    with _$ProviderModelArchitectureDto {
  const factory ProviderModelArchitectureDto({
    @JsonKey(name: 'input_modalities')
    @Default(<String>[])
    List<String> inputModalities,
    @JsonKey(name: 'output_modalities')
    @Default(<String>[])
    List<String> outputModalities,
  }) = _ProviderModelArchitectureDto;

  factory ProviderModelArchitectureDto.fromJson(Map<String, Object?> json) =>
      _$ProviderModelArchitectureDtoFromJson(json);
}
