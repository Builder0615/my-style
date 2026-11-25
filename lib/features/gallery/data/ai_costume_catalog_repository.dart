import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../domain/catalog_asset.dart';
import 'catalog_repository.dart';
import 'ai_costume_catalog_dto.dart';

/// Adapts the public AI Costume menswear catalog to the app's catalog model.
///
/// The site's image Worker requires same-origin browser requests. The app does
/// not imitate those headers: it reads the same licensed originals and
/// thumbnails from their public GitHub repository paths instead.
class AiCostumeCatalogRepository implements CatalogRepository {
  AiCostumeCatalogRepository(this._dio);

  static final _workerManifestUri = Uri.parse(
    'https://ai-costume-zh.lwmlxy520.workers.dev/data.json',
  );
  static final _staticPlanUri = Uri.parse(
    'https://raw.githubusercontent.com/lwmxiaobei/ai-costume/main/output/menswear-1200/plan.json',
  );
  static const _rawHost = 'raw.githubusercontent.com';
  static const _rawPathPrefix =
      '/lwmxiaobei/ai-costume/main/output/menswear-1200';
  static const _sourceUrl = 'https://ai-costume-zh.lwmlxy520.workers.dev/';
  static const _author = 'lwmxiaobei (@linxiaobei888)';
  static const _license = 'CC BY-ND 4.0';
  static const _licenseUrl = 'https://creativecommons.org/licenses/by-nd/4.0/';

  static const _categories = <String, String>{
    '春': 'Spring',
    '夏': 'Summer',
    '秋': 'Autumn',
    '冬': 'Winter',
    '内衣': 'Underwear',
    '派对': 'Party',
    '泳装': 'Swimwear',
    '性感': 'Sexy',
  };

  final Dio _dio;

  @override
  Future<List<CatalogAsset>> fetchAssets() async {
    try {
      return await _fetchStaticPlan();
    } on Object catch (planError) {
      try {
        return await _fetchWorkerManifest();
      } on Object {
        throw planError;
      }
    }
  }

  Future<List<CatalogAsset>> _fetchStaticPlan() async {
    final decoded = await _loadJson(_staticPlanUri);
    final manifest = AiCostumePlanManifestDto.fromJson(decoded);
    final assets = manifest.items
        .map(_assetFromPlanItem)
        .whereType<CatalogAsset>()
        .toList(growable: false);
    if (manifest.total > 0 && assets.isEmpty) {
      throw const FormatException(
        'AI Costume static plan contains no usable items.',
      );
    }
    return assets;
  }

  Future<List<CatalogAsset>> _fetchWorkerManifest() async {
    final decoded = await _loadJson(_workerManifestUri);
    final manifest = AiCostumeCatalogManifestDto.fromJson(decoded);
    final assets = manifest.items
        .map(_assetFromItem)
        .whereType<CatalogAsset>()
        .toList(growable: false);
    if (manifest.total > 0 && assets.isEmpty) {
      throw const FormatException(
        'AI Costume Worker catalog contains no usable items.',
      );
    }
    return assets;
  }

  Future<Map<String, Object?>> _loadJson(Uri uri) async {
    final response = await _dio.get<Object?>(
      uri.toString(),
      options: Options(
        responseType: ResponseType.json,
        receiveTimeout: const Duration(seconds: 18),
      ),
    );
    final body = response.data;
    final decoded = body is String ? jsonDecode(body) : body;
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('AI Costume catalog has an invalid shape.');
    }
    return _stringKeyMap(decoded);
  }

  @override
  Future<Uint8List> fetchImage(String url) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const FormatException('AI Costume image is empty.');
    }
    return Uint8List.fromList(data);
  }

  CatalogAsset? _assetFromItem(AiCostumeCatalogItemDto item) {
    final id = item.id;
    final category = item.category;
    final rawKeywords = item.keywords;
    final englishKeywords = item.keywordLocales?.english ?? const <String>[];
    if (id == null ||
        category == null ||
        rawKeywords == null ||
        item.gender != '男装' ||
        !_categories.containsKey(category)) {
      return null;
    }
    return _createAsset(
      id: id,
      category: category,
      rawKeywords: rawKeywords,
      englishKeywords: englishKeywords,
      imagePath: item.original,
      thumbnailPath: item.thumbnail,
    );
  }

  CatalogAsset? _assetFromPlanItem(AiCostumePlanItemDto item) {
    final id = item.id;
    final category = item.category;
    final rawKeywords = item.keywords;
    if (id == null ||
        category == null ||
        rawKeywords == null ||
        !_categories.containsKey(category)) {
      return null;
    }
    return _createAsset(
      id: id,
      category: category,
      rawKeywords: rawKeywords,
      englishKeywords: const <String>[],
      imagePath: item.plannedImage,
      thumbnailPath: null,
      titleZhOverride: item.name,
      promptZhOverride: item.description,
    );
  }

  CatalogAsset? _createAsset({
    required String id,
    required String category,
    required String rawKeywords,
    required List<String> englishKeywords,
    required String? imagePath,
    required String? thumbnailPath,
    String? titleZhOverride,
    String? promptZhOverride,
  }) {
    final imageName = _safeFileName(imagePath, fallback: '$id.png');
    final thumbnailName = _safeFileName(thumbnailPath, fallback: '$id.webp');
    if (imageName == null || thumbnailName == null) return null;

    final chineseTerms = rawKeywords
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .skip(2)
        .toList(growable: false);
    final englishTerms = englishKeywords.skip(2).toList(growable: false);
    final titleZh =
        titleZhOverride ??
        (chineseTerms.isEmpty ? '$category · $id' : chineseTerms.first);
    final titleEn = englishTerms.isEmpty
        ? '${_categories[category]} outfit'
        : englishTerms.first;
    final promptZh =
        promptZhOverride ??
        (chineseTerms.isEmpty ? titleZh : chineseTerms.join('；'));
    final promptEn = englishTerms.isEmpty ? titleEn : englishTerms.join('; ');
    final adult = category == '内衣' || category == '性感';
    final tags = <String>{
      '男装',
      'Menswear',
      category,
      _categories[category]!,
      id,
      ...chineseTerms,
      ...englishTerms,
      if (adult) '18+',
    }.toList(growable: false);

    return CatalogAsset(
      id: 'ai_costume:$id',
      titleZh: titleZh,
      titleEn: titleEn,
      category: GalleryCategory.outfit,
      categoryLabelZh: '男装 · $category',
      categoryLabelEn: 'Menswear · ${_categories[category]}',
      promptZh: promptZh,
      promptEn: promptEn,
      thumbnailUrl: _rawAssetUrl('thumbs', category, thumbnailName),
      imageUrl: _rawAssetUrl('images', category, imageName),
      sourceUrl: _sourceUrl,
      author: _author,
      license: _license,
      attribution: '$_author · $_sourceUrl · $_license · $_licenseUrl',
      isAdult: adult,
      gender: CatalogGender.male,
      imageMayBeSentToProvider: false,
      tags: tags,
    );
  }

  Map<String, Object?> _stringKeyMap(Map<Object?, Object?> value) => {
    for (final entry in value.entries)
      if (entry.key is String) entry.key! as String: entry.value,
  };

  String? _safeFileName(String? path, {required String fallback}) {
    final segments = path == null
        ? const <String>[]
        : Uri.tryParse(path)?.pathSegments;
    final candidate = segments == null || segments.isEmpty
        ? fallback
        : segments.last;
    if (!RegExp(r'^[A-Z0-9][A-Z0-9-]*\.(?:png|webp)$').hasMatch(candidate)) {
      return null;
    }
    return candidate;
  }

  String _rawAssetUrl(String directory, String category, String filename) =>
      Uri.https(
        _rawHost,
        '$_rawPathPrefix/$directory/$category/$filename',
      ).toString();
}
