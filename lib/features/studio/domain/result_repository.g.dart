// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'result_repository.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GeneratedRecord _$GeneratedRecordFromJson(Map<String, dynamic> json) =>
    _GeneratedRecord(
      id: json['id'] as String,
      path: json['path'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
      mimeType: json['mimeType'] as String? ?? 'image/png',
    );

Map<String, dynamic> _$GeneratedRecordToJson(_GeneratedRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'path': instance.path,
      'savedAt': instance.savedAt.toIso8601String(),
      'mimeType': instance.mimeType,
    };
