import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../../core/logging/dio_log_interceptor.dart';
import '../../features/settings/domain/provider_profile.dart';
import '../../features/settings/domain/provider_repository.dart';
import '../../features/studio/domain/generation_gateway.dart';
import '../../features/studio/domain/generation_types.dart';
import '../../features/studio/domain/provider_adapter.dart';
import '../../features/studio/domain/prompt_optimization_gateway.dart';
import 'adapters/agnes_image_adapter.dart';
import 'adapters/google_gemini_adapter.dart';
import 'adapters/openai_compatible_adapter.dart';
import 'adapters/openai_images_adapter.dart';
import 'adapters/qwen_image_adapter.dart';
import 'adapters/seedream_adapter.dart';
import 'adapters/stability_ai_adapter.dart';
import 'provider_adapter.dart';

export '../../features/studio/domain/generation_gateway.dart';
export '../../features/studio/domain/generation_types.dart';
export '../../features/studio/domain/photo_repository.dart';

class DirectGenerationGateway
    implements GenerationGateway, PromptOptimizationGateway {
  DirectGenerationGateway({
    required this._providerRepository,
    required Logger logger,
    Dio? dio,
    List<ProviderAdapter>? adapters,
  }) : _logger = logger,
       _dio = dio ?? _createDio() {
    if (!_dio.interceptors.any(
      (interceptor) => interceptor is DioLogInterceptor,
    )) {
      _dio.interceptors.add(DioLogInterceptor(logger));
    }
    final registeredAdapters = adapters ?? _createDefaultAdapters(_dio);
    _adapters = {
      for (final adapter in registeredAdapters) adapter.providerId: adapter,
    };
  }

  final ProviderRepository _providerRepository;
  final Logger _logger;
  final Dio _dio;
  late final Map<String, ProviderAdapter> _adapters;

  @override
  int maximumReferenceImagesFor(ProviderProfile profile) =>
      _adapters[profile.providerId]
          ?.capabilitiesFor(profile)
          .maximumReferenceImages ??
      0;

  @override
  Future<String> optimizePrompt({
    required ProviderProfile textProfile,
    required String basePrompt,
    required List<SelectedPhoto> photos,
    required List<String> photoRoles,
  }) async {
    final apiKey = await _providerRepository.readApiKey(textProfile);
    if (apiKey == null || apiKey.isEmpty) {
      throw const ProviderRequestException(ProviderFailureKind.authentication);
    }
    final stopwatch = Stopwatch()..start();
    _logger.i(
      () =>
          '[DirectGenerationGateway] Prompt optimization started provider=${textProfile.providerId} referenceImages=${photos.length}',
    );
    try {
      final prompt = await _requestOptimizedPrompt(
        profile: textProfile,
        apiKey: apiKey,
        basePrompt: basePrompt,
        photos: photos,
        photoRoles: photoRoles,
      );
      final normalized = prompt.trim();
      if (normalized.isEmpty) {
        throw const ProviderRequestException(ProviderFailureKind.request);
      }
      _logger.i(
        () =>
            '[DirectGenerationGateway] Prompt optimization completed provider=${textProfile.providerId} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      return normalized.length > 12000
          ? normalized.substring(0, 12000)
          : normalized;
    } on ProviderRequestException catch (error) {
      _logger.w(
        () =>
            '[DirectGenerationGateway] Prompt optimization failed provider=${textProfile.providerId} reason=${error.kind.name} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      rethrow;
    } on DioException catch (error) {
      final failure = _mapDioFailure(error);
      _logger.w(
        () =>
            '[DirectGenerationGateway] Prompt optimization failed provider=${textProfile.providerId} reason=${failure.name} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      throw ProviderRequestException(failure);
    } on SocketException {
      _logger.w(
        () =>
            '[DirectGenerationGateway] Prompt optimization failed provider=${textProfile.providerId} reason=network duration=${stopwatch.elapsedMilliseconds}ms',
      );
      throw const ProviderRequestException(ProviderFailureKind.network);
    } on Object catch (error) {
      _logger.e(
        () =>
            '[DirectGenerationGateway] Prompt optimization failed provider=${textProfile.providerId} error=${error.runtimeType} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      rethrow;
    }
  }

  @override
  Future<GenerationResult> generate({
    required ProviderProfile profile,
    required String prompt,
    required List<SelectedPhoto> photos,
  }) async {
    final adapter = _adapters[profile.providerId];
    if (adapter == null) {
      _logger.w(
        () =>
            '[DirectGenerationGateway] Generation rejected provider=${profile.providerId} reason=unsupportedProvider',
      );
      throw const ProviderRequestException(ProviderFailureKind.request);
    }
    final capabilities = adapter.capabilitiesFor(profile);
    if (!capabilities.supportsTextToImage ||
        (photos.isNotEmpty &&
            (!capabilities.supportsImageToImage ||
                photos.length > capabilities.maximumReferenceImages))) {
      _logger.w(
        () =>
            '[DirectGenerationGateway] Generation rejected provider=${profile.providerId} reason=unsupportedInput referenceImages=${photos.length}',
      );
      throw const ProviderRequestException(
        ProviderFailureKind.unsupportedInput,
      );
    }
    final stopwatch = Stopwatch()..start();
    _logger.i(
      () =>
          '[DirectGenerationGateway] Generation started provider=${profile.providerId} referenceImages=${photos.length}',
    );
    try {
      final apiKey = await _providerRepository.readApiKey(profile);
      if (apiKey == null || apiKey.isEmpty) {
        throw const ProviderRequestException(
          ProviderFailureKind.authentication,
        );
      }
      final result = await adapter.generate(
        profile: profile,
        apiKey: apiKey,
        prompt: prompt,
        photos: photos,
      );
      _logger.i(
        () =>
            '[DirectGenerationGateway] Generation completed provider=${profile.providerId} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      return result;
    } on ProviderRequestException catch (error) {
      _logger.w(
        () =>
            '[DirectGenerationGateway] Generation failed provider=${profile.providerId} reason=${error.kind.name} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      rethrow;
    } on DioException catch (error) {
      final failure = _mapDioFailure(error);
      _logger.w(
        () =>
            '[DirectGenerationGateway] Generation failed provider=${profile.providerId} reason=${failure.name} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      throw ProviderRequestException(failure);
    } on SocketException {
      _logger.w(
        () =>
            '[DirectGenerationGateway] Generation failed provider=${profile.providerId} reason=network duration=${stopwatch.elapsedMilliseconds}ms',
      );
      throw const ProviderRequestException(ProviderFailureKind.network);
    } catch (error) {
      _logger.e(
        () =>
            '[DirectGenerationGateway] Generation failed provider=${profile.providerId} error=${error.runtimeType} duration=${stopwatch.elapsedMilliseconds}ms',
      );
      rethrow;
    }
  }

  static Dio _createDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(minutes: 5),
    ),
  );

  static List<ProviderAdapter> _createDefaultAdapters(Dio dio) => [
    OpenAiImagesAdapter(dio),
    GoogleGeminiAdapter(dio),
    SeedreamAdapter(dio),
    QwenImageAdapter(dio),
    StabilityAiAdapter(dio),
    AgnesImageAdapter(dio),
    OpenAiCompatibleAdapter(dio),
  ];

  Future<String> _requestOptimizedPrompt({
    required ProviderProfile profile,
    required String apiKey,
    required String basePrompt,
    required List<SelectedPhoto> photos,
    required List<String> photoRoles,
  }) async {
    final roles = [
      for (var index = 0; index < photos.length; index++)
        'Image ${index + 1}: ${index < photoRoles.length ? photoRoles[index] : 'fashion reference'}',
    ].join('\n');
    const systemPrompt =
        'You optimize image-generation prompts. Inspect every supplied image and '
        'preserve the requested identity, garment details, pose, framing, camera '
        'view and full-body composition. Return only one polished image-generation '
        'prompt in English, with no preamble, markdown, analysis or alternatives. '
        'Preserve every explicit background instruction from the draft. If the '
        'draft does not request a different background, require a fully '
        'transparent background with a real alpha channel, with no white or gray '
        'backdrop, scenery, floor or props. Never weaken safety rules and never '
        'invent personal identity details that are not visible.';
    final textPrompt = [
      'Rewrite the following draft into clearer visual instructions for an image '
          'model. Keep all non-negotiable reference roles and output constraints.',
      if (roles.isNotEmpty) 'Reference images:\n$roles',
      'Draft:\n$basePrompt',
    ].join('\n\n');

    switch (profile.providerId) {
      case 'google-gemini':
        final uri = _textEndpoint(
          profile.baseUrl,
          'models/${Uri.encodeComponent(profile.model)}:generateContent',
        );
        final response = await _dio.post<Object?>(
          uri.toString(),
          options: Options(
            headers: {
              'x-goog-api-key': apiKey,
              'Content-Type': 'application/json',
            },
          ),
          data: {
            'systemInstruction': {
              'parts': [
                {'text': systemPrompt},
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': textPrompt},
                  for (final photo in photos)
                    {
                      'inline_data': {
                        'mime_type': photo.mimeType,
                        'data': base64Encode(photo.bytes),
                      },
                    },
                ],
              },
            ],
            'generationConfig': {'temperature': 0.2, 'maxOutputTokens': 1400},
          },
        );
        return _extractGeminiText(response.data);
      case 'anthropic-claude':
        final uri = _textEndpoint(profile.baseUrl, 'messages');
        final response = await _dio.post<Object?>(
          uri.toString(),
          options: Options(
            headers: {
              'x-api-key': apiKey,
              'anthropic-version': '2023-06-01',
              'Content-Type': 'application/json',
            },
          ),
          data: {
            'model': profile.model,
            'max_tokens': 1400,
            'temperature': 0.2,
            'system': systemPrompt,
            'messages': [
              {
                'role': 'user',
                'content': [
                  {'type': 'text', 'text': textPrompt},
                  for (final photo in photos)
                    {
                      'type': 'image',
                      'source': {
                        'type': 'base64',
                        'media_type': photo.mimeType,
                        'data': base64Encode(photo.bytes),
                      },
                    },
                ],
              },
            ],
          },
        );
        return _extractAnthropicText(response.data);
      default:
        final path = profile.providerId == 'opencode-go'
            ? 'v1/chat/completions'
            : 'chat/completions';
        final uri = _textEndpoint(profile.baseUrl, path);
        final response = await _dio.post<Object?>(
          uri.toString(),
          options: Options(
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
            },
          ),
          data: {
            'model': profile.model,
            'temperature': 0.2,
            'max_tokens': 1400,
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {
                'role': 'user',
                'content': [
                  {'type': 'text', 'text': textPrompt},
                  for (final photo in photos)
                    {
                      'type': 'image_url',
                      'image_url': {
                        'url':
                            'data:${photo.mimeType};base64,${base64Encode(photo.bytes)}',
                      },
                    },
                ],
              },
            ],
          },
        );
        return _extractOpenAiText(response.data);
    }
  }

  Uri _textEndpoint(String baseUrl, String path) {
    final base = Uri.parse(baseUrl.trim());
    final basePath = base.path.replaceAll(RegExp(r'/+$'), '');
    return base.replace(path: '$basePath/$path', query: null, fragment: null);
  }

  String _extractOpenAiText(Object? response) {
    final data = _asStringMap(response);
    final choices = data['choices'];
    if (choices is List && choices.isNotEmpty) {
      final message = _asStringMap(_asStringMap(choices.first)['message']);
      final content = message['content'];
      if (content is String && content.trim().isNotEmpty) return content;
      if (content is List) {
        final text = content
            .map(_asStringMap)
            .where((part) => part['text'] is String)
            .map((part) => part['text']! as String)
            .join('\n')
            .trim();
        if (text.isNotEmpty) return text;
      }
    }
    throw const ProviderRequestException(ProviderFailureKind.request);
  }

  String _extractGeminiText(Object? response) {
    final candidates = _asStringMap(response)['candidates'];
    if (candidates is List && candidates.isNotEmpty) {
      final content = _asStringMap(_asStringMap(candidates.first)['content']);
      final parts = content['parts'];
      if (parts is List) {
        final text = parts
            .map(_asStringMap)
            .where((part) => part['text'] is String)
            .map((part) => part['text']! as String)
            .join('\n')
            .trim();
        if (text.isNotEmpty) return text;
      }
    }
    throw const ProviderRequestException(ProviderFailureKind.request);
  }

  String _extractAnthropicText(Object? response) {
    final content = _asStringMap(response)['content'];
    if (content is List) {
      final text = content
          .map(_asStringMap)
          .where((part) => part['type'] == 'text' && part['text'] is String)
          .map((part) => part['text']! as String)
          .join('\n')
          .trim();
      if (text.isNotEmpty) return text;
    }
    throw const ProviderRequestException(ProviderFailureKind.request);
  }

  Map<String, Object?> _asStringMap(Object? value) {
    if (value is Map<Object?, Object?>) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const ProviderRequestException(ProviderFailureKind.request);
  }

  ProviderFailureKind _mapDioFailure(DioException error) {
    final status = error.response?.statusCode;
    if (status == 401) return ProviderFailureKind.authentication;
    if (status == 403) {
      final response = error.response?.data;
      final errorBody = response is Map<Object?, Object?>
          ? response['error']
          : null;
      final code = errorBody is Map<Object?, Object?>
          ? '${errorBody['code'] ?? ''} ${errorBody['type'] ?? ''}'
                .toLowerCase()
          : '';
      if (code.contains('moderation') ||
          code.contains('safety') ||
          code.contains('content')) {
        return ProviderFailureKind.moderation;
      }
      return ProviderFailureKind.authentication;
    }
    if (status == 402 || status == 429) return ProviderFailureKind.quota;
    if (status == 400 || status == 422) return ProviderFailureKind.request;
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ProviderFailureKind.network;
    }
    return ProviderFailureKind.request;
  }
}
