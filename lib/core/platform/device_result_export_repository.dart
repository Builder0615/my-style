import 'package:gal/gal.dart';
import 'package:logger/logger.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/studio/domain/generation_types.dart';
import '../../features/studio/domain/result_export_repository.dart';

class DeviceResultExportRepository implements ResultExportRepository {
  DeviceResultExportRepository(this._logger);

  final Logger _logger;

  @override
  Future<void> saveToGallery(GenerationResult image) async {
    try {
      await _saveImage(image);
      _logger.i(
        () =>
            '[DeviceResultExportRepository] Gallery save completed mimeType=${image.mimeType}',
      );
    } catch (error) {
      _logger.e(
        () =>
            '[DeviceResultExportRepository] Gallery save failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  @override
  Future<bool> shareImage(GenerationResult image) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          title: 'My Style',
          files: [XFile.fromData(image.bytes, mimeType: image.mimeType)],
          fileNameOverrides: ['my-style-try-on.${_extension(image.mimeType)}'],
        ),
      );
      final shared = result.status == ShareResultStatus.success;
      _logger.i(
        () =>
            '[DeviceResultExportRepository] Share sheet completed status=${result.status.name}',
      );
      return shared;
    } catch (error) {
      _logger.e(
        () =>
            '[DeviceResultExportRepository] Share failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  Future<void> _saveImage(GenerationResult image) async =>
      await Gal.putImageBytes(
        image.bytes,
        name: 'my-style-${DateTime.now().millisecondsSinceEpoch}',
      );

  String _extension(String mimeType) => switch (mimeType) {
    'image/jpeg' => 'jpg',
    'image/webp' => 'webp',
    'image/gif' => 'gif',
    _ => 'png',
  };
}
