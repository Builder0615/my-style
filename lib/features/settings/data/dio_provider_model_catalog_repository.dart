import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../domain/provider_model.dart';
import 'provider_model_catalog_dto.dart';

class DioProviderModelCatalogRepository
    implements ProviderModelCatalogRepository {
  DioProviderModelCatalogRepository({
    required this._dio,
    required this._logger,
  });

  final Dio _dio;
  final Logger _logger;

  @override
  Future<List<ProviderModel>> fetchModels({
    required String providerId,
    required String baseUrl,
    required String apiKey,
  }) async {
    if (apiKey.trim().isEmpty) {
      throw const ProviderModelCatalogException(
        ProviderModelCatalogFailure.missingCredential,
      );
    }
    if (providerId == 'stability-ai') {
      throw const ProviderModelCatalogException(
        ProviderModelCatalogFailure.unsupported,
      );
    }

    final cleanBaseUrl = baseUrl.trim();
    final baseUri = Uri.tryParse(cleanBaseUrl);
    if (baseUri == null ||
        baseUri.scheme != 'https' ||
        baseUri.host.isEmpty ||
        baseUri.userInfo.isNotEmpty ||
        baseUri.hasQuery ||
        baseUri.hasFragment) {
      throw const ProviderModelCatalogException(
        ProviderModelCatalogFailure.request,
      );
    }

    final suffix = switch (providerId) {
      'openrouter' => 'images/models',
      'opencode-go' => 'v1/models',
      _ => 'models',
    };
    final basePath = baseUri.path.replaceAll(RegExp(r'/+$'), '');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (providerId == 'google-gemini')
        'x-goog-api-key': apiKey.trim()
      else if (providerId == 'anthropic-claude') ...{
        'x-api-key': apiKey.trim(),
        'anthropic-version': '2023-06-01',
      } else
        'Authorization': 'Bearer ${apiKey.trim()}',
    };

    try {
      final modelResults = <ProviderModel>[];
      var nextPageToken = '';
      var pageCount = 0;
      do {
        final uri = baseUri.replace(
          path: '$basePath/$suffix',
          queryParameters: {
            if (providerId == 'google-gemini') 'pageSize': '1000',
            if (nextPageToken.isNotEmpty) 'pageToken': nextPageToken,
          },
          fragment: null,
        );
        final response = await _dio.get<Object?>(
          uri.toString(),
          options: Options(headers: headers, responseType: ResponseType.json),
        );
        final envelope = ProviderModelCatalogDto.fromJson(
          _asMap(response.data),
        );
        final source = envelope.data.isNotEmpty
            ? envelope.data
            : envelope.models;
        modelResults.addAll(
          source
              .map((dto) => _toDomain(dto, providerId))
              .whereType<ProviderModel>(),
        );
        nextPageToken = providerId == 'google-gemini'
            ? envelope.nextPageToken ?? ''
            : '';
        pageCount++;
      } while (nextPageToken.isNotEmpty && pageCount < 5);
      final models = List<ProviderModel>.unmodifiable(modelResults);
      _logger.i(
        () =>
            '[DioProviderModelCatalogRepository] Provider model catalog loaded provider=$providerId count=${models.length} imageModels=${models.where((model) => model.supportsImageGeneration).length}',
      );
      return models;
    } on DioException catch (error) {
      final failure = _mapFailure(error);
      _logger.w(
        () =>
            '[DioProviderModelCatalogRepository] Provider model catalog failed provider=$providerId reason=${failure.name}',
      );
      throw ProviderModelCatalogException(failure);
    } on ProviderModelCatalogException {
      rethrow;
    } on Object catch (error) {
      _logger.w(
        () =>
            '[DioProviderModelCatalogRepository] Provider model catalog response invalid provider=$providerId error=${error.runtimeType}',
      );
      throw const ProviderModelCatalogException(
        ProviderModelCatalogFailure.invalidResponse,
      );
    }
  }

  ProviderModel? _toDomain(ProviderModelDto dto, String providerId) {
    final rawId = (dto.id?.trim().isNotEmpty ?? false)
        ? dto.id!.trim()
        : (dto.name?.trim() ?? '');
    if (rawId.isEmpty) return null;
    final id = rawId.startsWith('models/')
        ? rawId.substring('models/'.length)
        : rawId;
    final displayName = dto.displayName ?? dto.providerDisplayName;
    final name = (displayName?.trim().isNotEmpty ?? false)
        ? displayName!.trim()
        : (dto.name?.trim().isNotEmpty ?? false)
        ? dto.name!.trim().replaceFirst(RegExp(r'^models/'), '')
        : id;
    final outputModalities = <String>{
      ...dto.outputModalities.map((value) => value.toLowerCase()),
      ...?dto.architecture?.outputModalities.map(
        (value) => value.toLowerCase(),
      ),
      ...?dto.modalities?.output.map((value) => value.toLowerCase()),
    };
    final inputModalities = <String>{
      ...?dto.architecture?.inputModalities.map((value) => value.toLowerCase()),
      ...?dto.modalities?.input.map((value) => value.toLowerCase()),
    };
    final methods = dto.supportedGenerationMethods
        .map((value) => value.toLowerCase())
        .toSet();
    final type = dto.type?.toLowerCase() ?? '';
    final supportsImageGeneration =
        type == 'image' ||
        outputModalities.contains('image') ||
        _isVerifiedImageModelId(providerId, id) &&
            (providerId != 'google-gemini' ||
                methods.contains('generatecontent'));
    final supportsVideoGeneration =
        type == 'video' ||
        outputModalities.contains('video') ||
        _isVerifiedVideoModelId(providerId, id);
    final supportsTextGeneration =
        type == 'chat' ||
        type == 'text' ||
        type == 'language' ||
        outputModalities.contains('text') ||
        methods.contains('generatecontent') &&
            !supportsImageGeneration &&
            !supportsVideoGeneration ||
        !supportsImageGeneration &&
            !supportsVideoGeneration &&
            _isVerifiedTextModelId(id);
    final capabilities = <ProviderModelCapability>{
      if (supportsTextGeneration) ProviderModelCapability.text,
      if (supportsImageGeneration) ProviderModelCapability.image,
      if (supportsVideoGeneration) ProviderModelCapability.video,
    };
    final inferredModel = ProviderModelConfig.inferred(
      providerId: providerId,
      id: id,
      name: name,
      capabilities: capabilities,
    );
    final inputCapabilities = <ProviderModelInputCapability>{
      ...inferredModel.inputCapabilities,
      if (inputModalities.any(
        (value) =>
            value == 'image' ||
            value.startsWith('image/') ||
            value.contains('vision'),
      ))
        ProviderModelInputCapability.image,
    };
    return ProviderModel(
      id: id,
      name: name,
      capabilities: Set<ProviderModelCapability>.unmodifiable(capabilities),
      inputCapabilities: Set<ProviderModelInputCapability>.unmodifiable(
        inputCapabilities,
      ),
    );
  }

  bool _isVerifiedImageModelId(String providerId, String modelId) {
    final id = modelId.toLowerCase();
    return switch (providerId) {
      'openai-images' => id.startsWith('gpt-image') || id.startsWith('dall-e'),
      'google-gemini' =>
        id.startsWith('imagen') ||
            id.contains('gemini') && id.contains('image'),
      'agnes-ai' => id.contains('agnes-image'),
      'volcengine-seedream' => id.contains('seedream'),
      'aliyun-qwen-image' => id.contains('qwen-image'),
      'stability-ai' => id == 'core',
      _ => false,
    };
  }

  bool _isVerifiedVideoModelId(String providerId, String modelId) {
    final id = modelId.toLowerCase();
    return switch (providerId) {
      'openai-images' => id.startsWith('sora'),
      'google-gemini' => id.startsWith('veo'),
      _ => false,
    };
  }

  bool _isVerifiedTextModelId(String modelId) {
    final id = modelId.toLowerCase();
    final knownTextFamily =
        id.startsWith('gpt-') ||
        id.startsWith('chatgpt') ||
        id.startsWith('claude') ||
        id.startsWith('deepseek') ||
        id.startsWith('gemini') ||
        id.startsWith('llama') ||
        id.startsWith('mistral') ||
        id.startsWith('qwen') ||
        id.startsWith('minimax') ||
        id.startsWith('kimi') ||
        id.startsWith('glm') ||
        id.startsWith('grok') ||
        id.startsWith('o1') ||
        id.startsWith('o3') ||
        id.startsWith('o4');
    return knownTextFamily;
  }

  ProviderModelCatalogFailure _mapFailure(DioException error) {
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) {
      return ProviderModelCatalogFailure.unauthorized;
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ProviderModelCatalogFailure.network;
    }
    if (status == 404 || status == 405) {
      return ProviderModelCatalogFailure.unsupported;
    }
    return ProviderModelCatalogFailure.request;
  }

  Map<String, Object?> _asMap(Object? value) {
    if (value is Map<Object?, Object?>) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw const ProviderModelCatalogException(
      ProviderModelCatalogFailure.invalidResponse,
    );
  }
}
