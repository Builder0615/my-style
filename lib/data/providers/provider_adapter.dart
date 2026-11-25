import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../features/studio/domain/generation_types.dart';
import '../../features/studio/domain/provider_adapter.dart';

export '../../features/studio/domain/provider_adapter.dart';

abstract class DioProviderAdapter implements ProviderAdapter {
  DioProviderAdapter(this.dio);

  final Dio dio;

  Uri endpoint(String baseUrl, String path) {
    final base = Uri.parse(baseUrl.trim());
    final cleanPath = '${base.path.replaceAll(RegExp(r'/+$'), '')}/$path';
    return base.replace(path: cleanPath, query: null, fragment: null);
  }

  String dataUri(SelectedPhoto photo) =>
      'data:${photo.mimeType};base64,${base64Encode(photo.bytes)}';

  DioMediaType contentType(SelectedPhoto photo) {
    final parts = photo.mimeType.split('/');
    if (parts.length != 2 || parts.any((part) => part.isEmpty)) {
      return DioMediaType('image', 'jpeg');
    }
    return DioMediaType(parts.first, parts.last);
  }

  Future<GenerationResult> imageFromOpenAiStyleResponse(
    Object? response,
  ) async {
    final values = asList(asMap(response)['data']);
    if (values.isEmpty) {
      throw const ProviderRequestException(ProviderFailureKind.request);
    }
    final image = asMap(values.first);
    final mimeType = image['mime_type'] is String
        ? image['mime_type']! as String
        : 'image/png';
    final encoded = image['b64_json'];
    if (encoded is String && encoded.isNotEmpty) {
      return GenerationResult(base64Decode(encoded), mimeType: mimeType);
    }
    final url = image['url'];
    if (url is String) {
      final uri = Uri.tryParse(url);
      if (uri == null || uri.scheme != 'https') {
        throw const ProviderRequestException(ProviderFailureKind.request);
      }
      final downloaded = await dio.get<List<int>>(
        uri.toString(),
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = downloaded.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ProviderRequestException(ProviderFailureKind.request);
      }
      return GenerationResult(
        Uint8List.fromList(bytes),
        mimeType: _mimeTypeForUri(uri) ?? mimeType,
      );
    }
    throw const ProviderRequestException(ProviderFailureKind.request);
  }

  Map<String, Object?> asMap(Object? value) {
    if (value is Map<Object?, Object?>) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return const {};
  }

  List<Object?> asList(Object? value) =>
      value is List<Object?> ? value : const [];

  String? _mimeTypeForUri(Uri uri) {
    final path = uri.path.toLowerCase();
    if (path.endsWith('.jpg') || path.endsWith('.jpeg')) return 'image/jpeg';
    if (path.endsWith('.webp')) return 'image/webp';
    if (path.endsWith('.gif')) return 'image/gif';
    if (path.endsWith('.png')) return 'image/png';
    return null;
  }
}
