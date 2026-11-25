import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'generation_types.dart';

part 'result_repository.freezed.dart';
part 'result_repository.g.dart';

@freezed
abstract class GeneratedRecord with _$GeneratedRecord {
  const factory GeneratedRecord({
    required String id,
    required String path,
    required DateTime savedAt,
    @Default('image/png') String mimeType,
  }) = _GeneratedRecord;

  factory GeneratedRecord.fromJson(Map<String, Object?> json) =>
      _$GeneratedRecordFromJson(json);
}

abstract interface class ResultRepository {
  Future<String> save(GenerationResult result);
  Future<List<GeneratedRecord>> listRecords();
  Future<Uint8List> readRecord(GeneratedRecord record);
  Future<void> deleteRecord(GeneratedRecord record);
  Future<void> clearRecords();
}
