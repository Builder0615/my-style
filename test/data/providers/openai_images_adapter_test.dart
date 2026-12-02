import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posewear/data/providers/adapters/openai_images_adapter.dart';
import 'package:posewear/features/settings/domain/provider_profile.dart';

void main() {
  test(
    'requests PNG with a transparent background for gpt-image models',
    () async {
      late Map<String, Object?> body;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              body = Map<String, Object?>.from(options.data as Map);
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'data': [
                      {
                        'b64_json': base64Encode(const [1, 2, 3]),
                      },
                    ],
                  },
                ),
              );
            },
          ),
        );

      await OpenAiImagesAdapter(dio).generate(
        profile: _profile('gpt-image-1.5'),
        apiKey: 'test-key',
        prompt: 'transparent fashion subject',
        photos: const [],
      );

      expect(body['output_format'], 'png');
      expect(body['background'], 'transparent');
    },
  );

  test('does not force transparency on a legacy DALL-E model', () async {
    late Map<String, Object?> body;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            body = Map<String, Object?>.from(options.data as Map);
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'data': [
                    {
                      'b64_json': base64Encode(const [1, 2, 3]),
                    },
                  ],
                },
              ),
            );
          },
        ),
      );

    await OpenAiImagesAdapter(dio).generate(
      profile: _profile('dall-e-3'),
      apiKey: 'test-key',
      prompt: 'fashion subject',
      photos: const [],
    );

    expect(body.containsKey('background'), isFalse);
  });
}

ProviderProfile _profile(String model) => ProviderProfile(
  id: 'openai-test',
  providerId: 'openai-images',
  name: 'OpenAI Images',
  baseUrl: 'https://api.example.com/v1',
  protocol: 'OpenAI Images API',
  model: model,
  hasApiKey: true,
  supportsImageGeneration: true,
);
