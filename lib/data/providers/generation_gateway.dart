import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/dio_log_interceptor.dart';
import '../../features/settings/domain/provider_profile.dart';
import '../../features/settings/domain/provider_repository.dart';
import '../../features/studio/domain/generation_gateway.dart';
import '../../features/studio/domain/generation_types.dart';
import '../../features/studio/domain/provider_adapter.dart';
import '../../features/studio/domain/result_repository.dart';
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
export '../../features/studio/domain/result_repository.dart';

class LocalResultRepository implements ResultRepository {
  LocalResultRepository(this._logger, this._preferences);

  final Logger _logger;
  final SharedPreferences _preferences;
  static const _recordsKey = 'generation.records.v1';
  static const _maximumRecords = 50;

  @override
  Future<String> save(GenerationResult result) async {
    try {
      final root = await getApplicationDocumentsDirectory();
      final folder = Directory('${root.path}/posewear/results');
      await folder.create(recursive: true);
      final extension = switch (result.mimeType) {
        'image/jpeg' => 'jpg',
        'image/webp' => 'webp',
        'image/gif' => 'gif',
        'image/svg+xml' => 'svg',
        _ => 'png',
      };
      final path =
          '${folder.path}/try-on-${DateTime.now().millisecondsSinceEpoch}.$extension';
      await File(path).writeAsBytes(result.bytes, flush: true);
      final records = (await listRecords()).toList();
      records.insert(
        0,
        GeneratedRecord(
          id: path,
          path: path,
          savedAt: DateTime.now(),
          mimeType: result.mimeType,
        ),
      );
      for (final old in records.skip(_maximumRecords)) {
        await _deleteFileIfOwned(old.path);
      }
      await _saveRecords(records.take(_maximumRecords).toList());
      _logger.i(
        () =>
            '[LocalResultRepository] Generated image saved bytes=${result.bytes.length} format=$extension',
      );
      return path;
    } catch (error) {
      _logger.e(
        () =>
            '[LocalResultRepository] Generated image save failed error=${error.runtimeType}',
      );
      rethrow;
    }
  }

  @override
  Future<List<GeneratedRecord>> listRecords() async {
    final raw = _preferences.getString(_recordsKey);
    if (raw == null || raw.isEmpty) return const [];
    final folder = await _resultFolder();
    try {
      final decoded = jsonDecode(raw) as List<Object?>;
      final records = <GeneratedRecord>[];
      for (final entry in decoded.whereType<Map<String, Object?>>()) {
        try {
          final record = GeneratedRecord.fromJson(entry);
          if (!_isOwnedPath(record.path, folder.path)) continue;
          if (!await File(record.path).exists()) continue;
          records.add(record);
        } on Object {
          continue;
        }
      }
      return records;
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  Future<Uint8List> readRecord(GeneratedRecord record) async {
    final folder = await _resultFolder();
    if (!_isOwnedPath(record.path, folder.path)) {
      throw const FileSystemException('Record path is outside app storage.');
    }
    return File(record.path).readAsBytes();
  }

  @override
  Future<void> deleteRecord(GeneratedRecord record) async {
    final folder = await _resultFolder();
    if (!_isOwnedPath(record.path, folder.path)) return;
    await _deleteFileIfOwned(record.path);
    final records = (await listRecords())
        .where((item) => item.id != record.id)
        .toList(growable: false);
    await _saveRecords(records);
  }

  @override
  Future<void> clearRecords() async {
    final records = await listRecords();
    for (final record in records) {
      await _deleteFileIfOwned(record.path);
    }
    await _saveRecords(const []);
  }

  Future<Directory> _resultFolder() async {
    final root = await getApplicationDocumentsDirectory();
    final folder = Directory('${root.path}/posewear/results');
    await folder.create(recursive: true);
    return folder;
  }

  bool _isOwnedPath(String path, String folderPath) =>
      path.startsWith('$folderPath${Platform.pathSeparator}') &&
      !path.contains('..');

  Future<void> _deleteFileIfOwned(String path) async {
    final folder = await _resultFolder();
    if (!_isOwnedPath(path, folder.path)) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  Future<void> _saveRecords(List<GeneratedRecord> records) async {
    await _preferences.setString(
      _recordsKey,
      jsonEncode(records.map((record) => record.toJson()).toList()),
    );
  }
}

class DirectGenerationGateway implements GenerationGateway {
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
