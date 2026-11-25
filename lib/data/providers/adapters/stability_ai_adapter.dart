import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../generation_types.dart';
import '../provider_adapter.dart';
import '../provider_profile.dart';

class StabilityAiAdapter extends DioProviderAdapter {
  StabilityAiAdapter(super.dio);

  @override
  String get providerId => 'stability-ai';

  @override
  ProviderCapabilities capabilitiesFor(ProviderProfile profile) =>
      const ProviderCapabilities();

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String apiKey,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async {
    if (photos.isNotEmpty) {
      throw const ProviderRequestException(
        ProviderFailureKind.unsupportedInput,
      );
    }
    final form = FormData.fromMap({
      'prompt': prompt,
      'aspect_ratio': '2:3',
      'output_format': 'png',
    });
    final response = await dio.post<List<int>>(
      endpoint(profile.baseUrl, 'v2beta/stable-image/generate/core').toString(),
      data: form,
      options: Options(
        headers: {'Authorization': 'Bearer $apiKey', 'Accept': 'image/*'},
        responseType: ResponseType.bytes,
      ),
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ProviderRequestException(ProviderFailureKind.request);
    }
    return GenerationResult(Uint8List.fromList(bytes));
  }
}
