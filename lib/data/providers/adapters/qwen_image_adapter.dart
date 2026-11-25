import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class QwenImageAdapter extends DioProviderAdapter {
  QwenImageAdapter(super.dio);

  @override
  String get providerId => 'aliyun-qwen-image';

  @override
  ProviderCapabilities capabilitiesFor(ProviderProfile profile) {
    final maximumReferenceImages = switch (profile.model) {
      _ when profile.model.startsWith('qwen-image-3.0') => 3,
      _ when profile.model.startsWith('qwen-image-2.1') => 10,
      _ => 3,
    };
    return ProviderCapabilities(
      supportsImageToImage: true,
      maximumReferenceImages: maximumReferenceImages,
    );
  }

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
      'size': '1024x1536',
    };
    if (photos.isNotEmpty) {
      final images = photos
          .take(capabilitiesFor(profile).maximumReferenceImages)
          .map(dataUri)
          .toList(growable: false);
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
