import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class SeedreamAdapter extends DioProviderAdapter {
  SeedreamAdapter(super.dio);

  @override
  String get providerId => 'volcengine-seedream';

  @override
  ProviderCapabilities capabilitiesFor(ProviderProfile profile) {
    final model = profile.model;
    final tenImageModel =
        model.startsWith('doubao-seedream-5-5') ||
        model.startsWith('doubao-seedream-5-0-pro') ||
        model.startsWith('doubao-seedream-5-0-flash');
    return ProviderCapabilities(
      supportsImageToImage: true,
      maximumReferenceImages: tenImageModel ? 10 : 14,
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
      'size': '2K',
      'output_format': 'png',
      'response_format': 'b64_json',
      'watermark': true,
    };
    if (photos.isNotEmpty) {
      final images = photos.take(14).map(dataUri).toList(growable: false);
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
