// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'posewear_catalog_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PoseWearAngleDto _$PoseWearAngleDtoFromJson(Map<String, dynamic> json) =>
    _PoseWearAngleDto(
      titleZh: _nullableCatalogString(json['zh']),
      titleEn: _nullableCatalogString(json['en']),
      thumbnail: _nullableCatalogString(json['t']),
      image: _nullableCatalogString(json['i']),
    );

Map<String, dynamic> _$PoseWearAngleDtoToJson(_PoseWearAngleDto instance) =>
    <String, dynamic>{
      'zh': instance.titleZh,
      'en': instance.titleEn,
      't': instance.thumbnail,
      'i': instance.image,
    };

_PoseWearCatalogManifestDto _$PoseWearCatalogManifestDtoFromJson(
  Map<String, dynamic> json,
) => _PoseWearCatalogManifestDto(
  items:
      (json['items'] as List<dynamic>?)
          ?.map(
            (e) => PoseWearCatalogItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$PoseWearCatalogManifestDtoToJson(
  _PoseWearCatalogManifestDto instance,
) => <String, dynamic>{'items': instance.items};

_PoseWearCatalogItemDto _$PoseWearCatalogItemDtoFromJson(
  Map<String, dynamic> json,
) => _PoseWearCatalogItemDto(
  id: _nullableCatalogString(json['id']),
  number: _nullableCatalogString(json['no']),
  titleZh: _nullableCatalogString(json['ti']),
  titleEn: _nullableCatalogString(json['titleEn']),
  titleEnShort: _nullableCatalogString(json['tiEn']),
  titleEnSnake: _nullableCatalogString(json['name_en']),
  titleJa: _nullableCatalogString(json['ja']),
  promptZh: _nullableCatalogString(json['zh']),
  promptEn: _nullableCatalogString(json['en']),
  promptZhAlternate: _nullableCatalogString(json['promptZh']),
  promptEnAlternate: _nullableCatalogString(json['promptEn']),
  image: _nullableCatalogString(json['i']),
  mediumImage: _nullableCatalogString(json['m']),
  thumbnail: _nullableCatalogString(json['t']),
  isAdult: json['a'] == null ? false : _adultFlagFromJson(json['a']),
  category: _nullableCatalogString(json['cat']),
  line: _nullableCatalogString(json['line']),
  section: _nullableCatalogString(json['sec']),
  length: _nullableCatalogString(json['len']),
  hairStyle: _nullableCatalogString(json['st']),
  isPopular: json['rk'] == null ? false : _truthyCatalogFlag(json['rk']),
  isFeatured: json['rc'] == null ? false : _truthyCatalogFlag(json['rc']),
  angles:
      (json['angles'] as List<dynamic>?)
          ?.map((e) => PoseWearAngleDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$PoseWearCatalogItemDtoToJson(
  _PoseWearCatalogItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'no': instance.number,
  'ti': instance.titleZh,
  'titleEn': instance.titleEn,
  'tiEn': instance.titleEnShort,
  'name_en': instance.titleEnSnake,
  'ja': instance.titleJa,
  'zh': instance.promptZh,
  'en': instance.promptEn,
  'promptZh': instance.promptZhAlternate,
  'promptEn': instance.promptEnAlternate,
  'i': instance.image,
  'm': instance.mediumImage,
  't': instance.thumbnail,
  'a': instance.isAdult,
  'cat': instance.category,
  'line': instance.line,
  'sec': instance.section,
  'len': instance.length,
  'st': instance.hairStyle,
  'rk': instance.isPopular,
  'rc': instance.isFeatured,
  'angles': instance.angles,
};
