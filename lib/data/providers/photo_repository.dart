import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

import 'generation_gateway.dart';

class LocalPhotoRepository implements PhotoRepository {
  LocalPhotoRepository({required this._logger, ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final Logger _logger;
  final ImagePicker _picker;

  @override
  Future<SelectedPhoto?> choosePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 86,
      );
      if (file == null) {
        _logger.d(() => '[LocalPhotoRepository] Photo selection cancelled.');
        return null;
      }
      final bytes = await file.readAsBytes();
      final mimeType = file.mimeType ?? 'image/jpeg';
      _logger.i(
        () =>
            '[LocalPhotoRepository] Photo selected format=$mimeType bytes=${bytes.length}',
      );
      return SelectedPhoto(bytes: bytes, mimeType: mimeType);
    } catch (error) {
      _logger.w(
        () =>
            '[LocalPhotoRepository] Photo selection failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }
}
