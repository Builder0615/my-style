import 'dart:convert';

import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class GoogleGeminiAdapter extends DioProviderAdapter {
  GoogleGeminiAdapter(super.dio);

  @override
  String get providerId => 'google-gemini';

  @override
  ProviderCapabilities capabilitiesFor(ProviderProfile profile) =>
      const ProviderCapabilities(
        supportsImageToImage: true,
        maximumReferenceImages: 14,
      );

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String apiKey,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async {
    final input = <Map<String, Object?>>[];
    for (final photo in photos.take(14)) {
      input.add({
        'type': 'image',
        'mime_type': photo.mimeType,
        'data': base64Encode(photo.bytes),
      });
    }
    input.add({'type': 'text', 'text': prompt});
    final response = await dio.post<Object?>(
      endpoint(profile.baseUrl, 'interactions').toString(),
      data: {
        'model': profile.model,
        'input': input,
        'response_format': {
          'type': 'image',
          'mime_type': 'image/png',
          'aspect_ratio': '2:3',
          'image_size': '2K',
        },
      },
      options: Options(
        headers: {'x-goog-api-key': apiKey, 'Api-Revision': '2026-05-20'},
        responseType: ResponseType.json,
      ),
    );
    final body = asMap(response.data);
    final outputImage = asMap(body['output_image']);
    final directData = outputImage['data'];
    if (directData is String && directData.isNotEmpty) {
      return GenerationResult(
        base64Decode(directData),
        mimeType: outputImage['mime_type'] as String? ?? 'image/png',
      );
    }
    final steps = asList(body['steps']);
    for (final step in steps.reversed) {
      final blockList = asList(asMap(step)['content']);
      for (final block in blockList.reversed) {
        final image = asMap(block);
        final imageData = image['data'];
        if (imageData is String && imageData.isNotEmpty) {
          return GenerationResult(
            base64Decode(imageData),
            mimeType: image['mime_type'] as String? ?? 'image/png',
          );
        }
      }
    }
    throw const ProviderRequestException(ProviderFailureKind.request);
  }
}
