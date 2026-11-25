import 'generation_types.dart';

abstract interface class ResultExportRepository {
  Future<void> saveToGallery(GenerationResult image);

  /// Returns true when the platform share sheet reports a selected activity.
  Future<bool> shareImage(GenerationResult image);
}
