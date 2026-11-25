import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'inspiration_repository.freezed.dart';
part 'inspiration_repository.g.dart';

@freezed
abstract class InspirationLook with _$InspirationLook {
  const factory InspirationLook({
    required String path,
    required String mimeType,
    @Default(<String>[]) List<String> referenceAssetIds,
  }) = _InspirationLook;

  factory InspirationLook.fromJson(Map<String, Object?> json) =>
      _$InspirationLookFromJson(json);
}

@freezed
abstract class DailyInspirationSnapshot with _$DailyInspirationSnapshot {
  const factory DailyInspirationSnapshot({
    required String dayKey,
    required DateTime generatedAt,
    required List<InspirationLook> looks,
  }) = _DailyInspirationSnapshot;

  factory DailyInspirationSnapshot.fromJson(Map<String, Object?> json) =>
      _$DailyInspirationSnapshotFromJson(json);
}

typedef InspirationLookContent = ({
  Uint8List bytes,
  String mimeType,
  List<String> referenceAssetIds,
});

abstract interface class InspirationRepository {
  Future<DailyInspirationSnapshot?> loadForDay(DateTime day);

  Future<Uint8List> readLook(InspirationLook look);

  Future<void> saveForDay(DateTime day, List<InspirationLookContent> looks);
}
