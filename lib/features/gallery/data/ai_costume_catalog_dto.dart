import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_costume_catalog_dto.freezed.dart';
part 'ai_costume_catalog_dto.g.dart';

String? _nullableString(Object? value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return null;
}

@freezed
abstract class AiCostumeCatalogManifestDto with _$AiCostumeCatalogManifestDto {
  const factory AiCostumeCatalogManifestDto({
    @Default(0) int total,
    @Default(<AiCostumeCatalogItemDto>[]) List<AiCostumeCatalogItemDto> items,
  }) = _AiCostumeCatalogManifestDto;

  factory AiCostumeCatalogManifestDto.fromJson(Map<String, Object?> json) =>
      _$AiCostumeCatalogManifestDtoFromJson(json);
}

@freezed
abstract class AiCostumeKeywordLocalesDto with _$AiCostumeKeywordLocalesDto {
  const factory AiCostumeKeywordLocalesDto({
    @JsonKey(name: 'en') @Default(<String>[]) List<String> english,
  }) = _AiCostumeKeywordLocalesDto;

  factory AiCostumeKeywordLocalesDto.fromJson(Map<String, Object?> json) =>
      _$AiCostumeKeywordLocalesDtoFromJson(json);
}

@freezed
abstract class AiCostumeCatalogItemDto with _$AiCostumeCatalogItemDto {
  const factory AiCostumeCatalogItemDto({
    @JsonKey(name: 'id', fromJson: _nullableString) String? id,
    @JsonKey(name: 'gender', fromJson: _nullableString) String? gender,
    @JsonKey(name: 'cat', fromJson: _nullableString) String? category,
    @JsonKey(name: 'kw', fromJson: _nullableString) String? keywords,
    @JsonKey(name: 'thumb', fromJson: _nullableString) String? thumbnail,
    @JsonKey(name: 'orig', fromJson: _nullableString) String? original,
    @JsonKey(name: 'kwLocales') AiCostumeKeywordLocalesDto? keywordLocales,
  }) = _AiCostumeCatalogItemDto;

  factory AiCostumeCatalogItemDto.fromJson(Map<String, Object?> json) =>
      _$AiCostumeCatalogItemDtoFromJson(json);
}

@freezed
abstract class AiCostumePlanManifestDto with _$AiCostumePlanManifestDto {
  const factory AiCostumePlanManifestDto({
    @Default(0) int total,
    @Default(<AiCostumePlanItemDto>[]) List<AiCostumePlanItemDto> items,
  }) = _AiCostumePlanManifestDto;

  factory AiCostumePlanManifestDto.fromJson(Map<String, Object?> json) =>
      _$AiCostumePlanManifestDtoFromJson(json);
}

@freezed
abstract class AiCostumePlanItemDto with _$AiCostumePlanItemDto {
  const factory AiCostumePlanItemDto({
    @JsonKey(name: 'id', fromJson: _nullableString) String? id,
    @JsonKey(name: 'category', fromJson: _nullableString) String? category,
    @JsonKey(name: 'name', fromJson: _nullableString) String? name,
    @JsonKey(name: 'description', fromJson: _nullableString)
    String? description,
    @JsonKey(name: 'keywords', fromJson: _nullableString) String? keywords,
    @JsonKey(name: 'plannedImage', fromJson: _nullableString)
    String? plannedImage,
  }) = _AiCostumePlanItemDto;

  factory AiCostumePlanItemDto.fromJson(Map<String, Object?> json) =>
      _$AiCostumePlanItemDtoFromJson(json);
}
