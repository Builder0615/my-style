// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inspiration_repository.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InspirationLook _$InspirationLookFromJson(Map<String, dynamic> json) =>
    _InspirationLook(
      path: json['path'] as String,
      mimeType: json['mimeType'] as String,
      referenceAssetIds:
          (json['referenceAssetIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$InspirationLookToJson(_InspirationLook instance) =>
    <String, dynamic>{
      'path': instance.path,
      'mimeType': instance.mimeType,
      'referenceAssetIds': instance.referenceAssetIds,
    };

_DailyInspirationSnapshot _$DailyInspirationSnapshotFromJson(
  Map<String, dynamic> json,
) => _DailyInspirationSnapshot(
  dayKey: json['dayKey'] as String,
  generatedAt: DateTime.parse(json['generatedAt'] as String),
  looks: (json['looks'] as List<dynamic>)
      .map((e) => InspirationLook.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DailyInspirationSnapshotToJson(
  _DailyInspirationSnapshot instance,
) => <String, dynamic>{
  'dayKey': instance.dayKey,
  'generatedAt': instance.generatedAt.toIso8601String(),
  'looks': instance.looks,
};
