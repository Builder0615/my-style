import 'dart:io';
import 'dart:typed_data';

import 'package:logger/logger.dart';
import 'package:native_cutout/native_cutout.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/studio/domain/background_removal_service.dart';

class NativeCutoutBackgroundRemovalService implements BackgroundRemovalService {
  NativeCutoutBackgroundRemovalService(this._logger);

  final Logger _logger;
  Future<void>? _preparation;
  Future<void> _queue = Future<void>.value();

  Future<void> warmUp() async {
    try {
      await (_preparation ??= _prepareModel());
    } catch (error) {
      _logger.w(
        () =>
            '[NativeCutoutBackgroundRemovalService] Segmentation model warm-up failed error=${error.runtimeType}',
      );
    }
  }

  @override
  Future<Uint8List> removeBackground(
    Uint8List imageBytes, {
    String mimeType = 'image/png',
  }) {
    final result = _queue.then(
      (_) => _removeBackground(imageBytes, mimeType: mimeType),
    );
    _queue = result.then<void>((_) {}, onError: (_, _) {});
    return result;
  }

  Future<Uint8List> _removeBackground(
    Uint8List imageBytes, {
    required String mimeType,
  }) async {
    await (_preparation ??= _prepareModel());
    final folder = await getTemporaryDirectory();
    final input = File(
      '${folder.path}/my-style-cutout-'
      '${DateTime.now().microsecondsSinceEpoch}${_extensionFor(mimeType)}',
    );
    await input.writeAsBytes(imageBytes, flush: true);
    try {
      final result = await NativeCutout.removeBackground(
        input.path,
        options: const CutoutOptions(cropToSubject: false, writeToCache: false),
      );
      switch (result) {
        case CutoutBytesSuccess(:final pngBytes):
          _logger.i(
            () => '[NativeCutoutBackgroundRemovalService] Cutout completed',
          );
          return pngBytes;
        case CutoutFileSuccess(:final path):
          try {
            return await File(path).readAsBytes();
          } finally {
            final output = File(path);
            if (await output.exists()) await output.delete();
          }
        case CutoutFailure(:final code):
          _logger.w(
            () =>
                '[NativeCutoutBackgroundRemovalService] Cutout failed reason=${code.name}',
          );
          throw BackgroundRemovalException(code.name);
      }
    } on BackgroundRemovalException {
      rethrow;
    } catch (error) {
      _logger.e(
        () =>
            '[NativeCutoutBackgroundRemovalService] Cutout failed error=${error.runtimeType}',
      );
      throw BackgroundRemovalException('processingFailed');
    } finally {
      if (await input.exists()) await input.delete();
    }
  }

  Future<void> _prepareModel() async {
    if (await NativeCutout.isModelAvailable()) return;
    _logger.i(
      () => '[NativeCutoutBackgroundRemovalService] Segmentation model unavailable; requesting download',
    );
    if (!await NativeCutout.downloadModel()) {
      throw const BackgroundRemovalException('modelUnavailable');
    }
    for (var attempt = 0; attempt < 90; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (await NativeCutout.isModelAvailable()) {
        _logger.i(
          () =>
              '[NativeCutoutBackgroundRemovalService] Segmentation model ready',
        );
        return;
      }
    }
    throw const BackgroundRemovalException('modelInstallTimeout');
  }

  String _extensionFor(String mimeType) => switch (mimeType) {
    'image/jpeg' => '.jpg',
    'image/webp' => '.webp',
    'image/gif' => '.gif',
    _ => '.png',
  };
}

class BackgroundRemovalException implements Exception {
  const BackgroundRemovalException(this.code);

  final String code;

  @override
  String toString() => 'BackgroundRemovalException($code)';
}
