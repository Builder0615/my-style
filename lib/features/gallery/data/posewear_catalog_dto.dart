import 'package:freezed_annotation/freezed_annotation.dart';

part 'posewear_catalog_dto.freezed.dart';
part 'posewear_catalog_dto.g.dart';

String? _nullableCatalogString(Object? value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (value is num) return value.toString();
  return null;
}

bool _adultFlagFromJson(Object? value) => value == true || value == 1;

bool _truthyCatalogFlag(Object? value) =>
    value == true ||
    value == 1 ||
    (value is String &&
        !const {'', '0', 'false', 'null'}.contains(value.trim().toLowerCase()));

@freezed
abstract class PoseWearAngleDto with _$PoseWearAngleDto {
  const factory PoseWearAngleDto({
    @JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? titleZh,
    @JsonKey(name: 'en', fromJson: _nullableCatalogString) String? titleEn,
    @JsonKey(name: 't', fromJson: _nullableCatalogString) String? thumbnail,
    @JsonKey(name: 'i', fromJson: _nullableCatalogString) String? image,
  }) = _PoseWearAngleDto;

  factory PoseWearAngleDto.fromJson(Map<String, Object?> json) =>
      _$PoseWearAngleDtoFromJson(json);
}

@freezed
abstract class PoseWearCatalogManifestDto with _$PoseWearCatalogManifestDto {
  const factory PoseWearCatalogManifestDto({
    @Default([]) List<PoseWearCatalogItemDto> items,
  }) = _PoseWearCatalogManifestDto;

  factory PoseWearCatalogManifestDto.fromJson(Map<String, Object?> json) =>
      _$PoseWearCatalogManifestDtoFromJson(json);
}

@freezed
abstract class PoseWearCatalogItemDto with _$PoseWearCatalogItemDto {
  const factory PoseWearCatalogItemDto({
    @JsonKey(name: 'id', fromJson: _nullableCatalogString) String? id,
    @JsonKey(name: 'no', fromJson: _nullableCatalogString) String? number,
    @JsonKey(name: 'ti', fromJson: _nullableCatalogString) String? titleZh,
    @JsonKey(name: 'titleEn', fromJson: _nullableCatalogString) String? titleEn,
    @JsonKey(name: 'tiEn', fromJson: _nullableCatalogString)
    String? titleEnShort,
    @JsonKey(name: 'name_en', fromJson: _nullableCatalogString)
    String? titleEnSnake,
    @JsonKey(name: 'ja', fromJson: _nullableCatalogString) String? titleJa,
    @JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? promptZh,
    @JsonKey(name: 'en', fromJson: _nullableCatalogString) String? promptEn,
    @JsonKey(name: 'promptZh', fromJson: _nullableCatalogString)
    String? promptZhAlternate,
    @JsonKey(name: 'promptEn', fromJson: _nullableCatalogString)
    String? promptEnAlternate,
    @JsonKey(name: 'i', fromJson: _nullableCatalogString) String? image,
    @JsonKey(name: 'm', fromJson: _nullableCatalogString) String? mediumImage,
    @JsonKey(name: 't', fromJson: _nullableCatalogString) String? thumbnail,
    @JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false)
    @Default(false)
    bool isAdult,
    @JsonKey(name: 'cat', fromJson: _nullableCatalogString) String? category,
    @JsonKey(name: 'line', fromJson: _nullableCatalogString) String? line,
    @JsonKey(name: 'sec', fromJson: _nullableCatalogString) String? section,
    @JsonKey(name: 'len', fromJson: _nullableCatalogString) String? length,
    @JsonKey(name: 'st', fromJson: _nullableCatalogString) String? hairStyle,
    @JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false)
    @Default(false)
    bool isPopular,
    @JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false)
    @Default(false)
    bool isFeatured,
    @JsonKey(name: 'angles') @Default([]) List<PoseWearAngleDto> angles,
  }) = _PoseWearCatalogItemDto;

  factory PoseWearCatalogItemDto.fromJson(Map<String, Object?> json) =>
      _$PoseWearCatalogItemDtoFromJson(json);
}
