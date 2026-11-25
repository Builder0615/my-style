import 'dart:typed_data';

class SelectedPhoto {
  const SelectedPhoto({required this.bytes, this.mimeType = 'image/jpeg'});

  final Uint8List bytes;
  final String mimeType;
}

class GenerationResult {
  const GenerationResult(this.bytes, {this.mimeType = 'image/png'});

  final Uint8List bytes;
  final String mimeType;
}

class ProviderRequestException implements Exception {
  const ProviderRequestException(this.kind);

  final ProviderFailureKind kind;
}

enum ProviderFailureKind {
  network,
  authentication,
  quota,
  moderation,
  request,
  unsupportedInput,
}
