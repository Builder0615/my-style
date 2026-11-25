// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_costume_catalog_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiCostumeCatalogManifestDto _$AiCostumeCatalogManifestDtoFromJson(
  Map<String, dynamic> json,
) => _AiCostumeCatalogManifestDto(
  total: (json['total'] as num?)?.toInt() ?? 0,
  items:
      (json['items'] as List<dynamic>?)
          ?.map(
            (e) => AiCostumeCatalogItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <AiCostumeCatalogItemDto>[],
);

Map<String, dynamic> _$AiCostumeCatalogManifestDtoToJson(
  _AiCostumeCatalogManifestDto instance,
) => <String, dynamic>{'total': instance.total, 'items': instance.items};

_AiCostumeKeywordLocalesDto _$AiCostumeKeywordLocalesDtoFromJson(
  Map<String, dynamic> json,
) => _AiCostumeKeywordLocalesDto(
  english:
      (json['en'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$AiCostumeKeywordLocalesDtoToJson(
  _AiCostumeKeywordLocalesDto instance,
) => <String, dynamic>{'en': instance.english};

_AiCostumeCatalogItemDto _$AiCostumeCatalogItemDtoFromJson(
  Map<String, dynamic> json,
) => _AiCostumeCatalogItemDto(
  id: _nullableString(json['id']),
  gender: _nullableString(json['gender']),
  category: _nullableString(json['cat']),
  keywords: _nullableString(json['kw']),
  thumbnail: _nullableString(json['thumb']),
  original: _nullableString(json['orig']),
  keywordLocales: json['kwLocales'] == null
      ? null
      : AiCostumeKeywordLocalesDto.fromJson(
          json['kwLocales'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$AiCostumeCatalogItemDtoToJson(
  _AiCostumeCatalogItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'gender': instance.gender,
  'cat': instance.category,
  'kw': instance.keywords,
  'thumb': instance.thumbnail,
  'orig': instance.original,
  'kwLocales': instance.keywordLocales,
};

_AiCostumePlanManifestDto _$AiCostumePlanManifestDtoFromJson(
  Map<String, dynamic> json,
) => _AiCostumePlanManifestDto(
  total: (json['total'] as num?)?.toInt() ?? 0,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => AiCostumePlanItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <AiCostumePlanItemDto>[],
);

Map<String, dynamic> _$AiCostumePlanManifestDtoToJson(
  _AiCostumePlanManifestDto instance,
) => <String, dynamic>{'total': instance.total, 'items': instance.items};

_AiCostumePlanItemDto _$AiCostumePlanItemDtoFromJson(
  Map<String, dynamic> json,
) => _AiCostumePlanItemDto(
  id: _nullableString(json['id']),
  category: _nullableString(json['category']),
  name: _nullableString(json['name']),
  description: _nullableString(json['description']),
  keywords: _nullableString(json['keywords']),
  plannedImage: _nullableString(json['plannedImage']),
);

Map<String, dynamic> _$AiCostumePlanItemDtoToJson(
  _AiCostumePlanItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'category': instance.category,
  'name': instance.name,
  'description': instance.description,
  'keywords': instance.keywords,
  'plannedImage': instance.plannedImage,
};
