import 'dart:typed_data';

/// Removes a generated image's background entirely on the device.
///
/// Implementations may fail when the native subject-segmentation model is
/// unavailable. Callers must treat that as an optional post-processing
/// failure and keep the original generated image.
abstract interface class BackgroundRemovalService {
  Future<Uint8List> removeBackground(
    Uint8List imageBytes, {
    String mimeType = 'image/png',
  });
}
