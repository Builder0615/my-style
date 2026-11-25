import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class OpenAiCompatibleAdapter extends DioProviderAdapter {
  OpenAiCompatibleAdapter(super.dio);

  @override
  String get providerId => 'openai-compatible';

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
    final body = <String, Object?>{
      'model': profile.model,
      'prompt': prompt,
      'n': 1,
      'size': '1024x1536',
      'response_format': 'b64_json',
    };
    if (photos.isNotEmpty) {
      final images = photos.take(4).map(dataUri).toList(growable: false);
      body['image'] = images.length == 1 ? images.first : images;
    }
    final response = await dio.post<Object?>(
      endpoint(profile.baseUrl, 'images/generations').toString(),
      data: body,
      options: Options(
        headers: {'Authorization': 'Bearer $apiKey'},
        responseType: ResponseType.json,
      ),
    );
    return imageFromOpenAiStyleResponse(response.data);
  }
}
