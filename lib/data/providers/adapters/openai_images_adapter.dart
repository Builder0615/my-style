import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class OpenAiImagesAdapter extends DioProviderAdapter {
  OpenAiImagesAdapter(super.dio);

  @override
  String get providerId => 'openai-images';

  @override
  ProviderCapabilities capabilitiesFor(ProviderProfile profile) =>
      const ProviderCapabilities(
        supportsImageToImage: true,
        maximumReferenceImages: 4,
      );

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String apiKey,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async {
    final requestsTransparentBackground = _supportsTransparentBackground(
      profile.model,
    );
    final uri = endpoint(
      profile.baseUrl,
      photos.isEmpty ? 'images/generations' : 'images/edits',
    );
    final headers = {'Authorization': 'Bearer $apiKey'};
    late final Response<Object?> response;
    if (photos.isEmpty) {
      response = await dio.post<Object?>(
        uri.toString(),
        data: {
          'model': profile.model,
          'prompt': prompt,
          'size': '1024x1536',
          'n': 1,
          'output_format': 'png',
          if (requestsTransparentBackground) 'background': 'transparent',
        },
        options: Options(headers: headers, responseType: ResponseType.json),
      );
    } else {
      final form = FormData();
      form.fields
        ..add(MapEntry('model', profile.model))
        ..add(MapEntry('prompt', prompt))
        ..add(const MapEntry('size', '1024x1536'))
        ..add(const MapEntry('output_format', 'png'))
        ..add(
          MapEntry(
            'background',
            requestsTransparentBackground ? 'transparent' : 'auto',
          ),
        );
      for (final (index, photo) in photos.take(4).indexed) {
        final extension = photo.mimeType.split('/').last;
        form.files.add(
          MapEntry(
            'image[]',
            MultipartFile.fromBytes(
              photo.bytes,
              filename: 'reference-${index + 1}.$extension',
              contentType: contentType(photo),
            ),
          ),
        );
      }
      response = await dio.post<Object?>(
        uri.toString(),
        data: form,
        options: Options(headers: headers, responseType: ResponseType.json),
      );
    }
    return imageFromOpenAiStyleResponse(response.data);
  }

  bool _supportsTransparentBackground(String model) =>
      model.startsWith('gpt-image-') || model.startsWith('chatgpt-image-');
}
