import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class AgnesImageAdapter extends DioProviderAdapter {
  AgnesImageAdapter(super.dio);

  @override
  String get providerId => 'agnes-ai';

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
      'size': '2K',
      'ratio': '2:3',
      if (photos.isEmpty) 'return_base64': true,
      if (photos.isNotEmpty)
        'extra_body': {
          'image': photos.map(dataUri).toList(growable: false),
          'response_format': 'b64_json',
        },
    };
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
