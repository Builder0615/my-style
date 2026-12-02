import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'catalog_asset.dart';
import 'catalog_repository.dart';
import 'posewear_catalog_dto.dart';

/// Loads the public PoseWear catalog manifest and its remotely hosted images.
/// Image files are never bundled into the application.
class PoseWearCatalogRepository implements CatalogRepository {
  PoseWearCatalogRepository(this._dio);

  static final _site = Uri.parse('https://posewear.pages.dev/');

  final Dio _dio;

  @override
  Future<List<CatalogAsset>> fetchAssets() async {
    final homeResponse = await _dio.get<String>(
      _site.toString(),
      options: Options(responseType: ResponseType.plain),
    );
    final html = homeResponse.data;
    if (html == null) throw const FormatException('Catalog home is empty.');

    final scriptPath = _firstMatch(
      html,
      RegExp(r'''(?:src=["'])([^"']*app\.[a-f0-9]+\.js)(?:["'])'''),
    );
    if (scriptPath == null) {
      throw const FormatException('Catalog manifest script was not found.');
    }
    final scriptUri = _site.resolve(scriptPath);
    final scriptResponse = await _dio.get<String>(
      scriptUri.toString(),
      options: Options(responseType: ResponseType.plain),
    );
    final script = scriptResponse.data;
    if (script == null) throw const FormatException('Catalog script is empty.');

    final assetBase = _assetBaseFromScript(script);
    final manifests = <String, String>{};
    final manifestPattern = RegExp(
      r'''["']/?assets/(poses|depths|costumes|anime|portraits)\.[a-f0-9]+\.json["']''',
    );
    for (final match in manifestPattern.allMatches(script)) {
      final value = match.group(0)!;
      final name = RegExp(r'(poses|depths|costumes|anime|portraits)\.')
          .firstMatch(value)
          ?.group(1);
      if (name != null) manifests[name] = value.substring(1, value.length - 1);
    }
    if (manifests.isEmpty) {
      throw const FormatException('Catalog data manifests were not found.');
    }

    final payloads = await Future.wait(
      manifests.entries.map((entry) async {
        final response = await _dio.get<Object?>(
          _site.resolve(entry.value).toString(),
          options: Options(responseType: ResponseType.json),
        );
        return (name: entry.key, items: _itemsFromResponse(response.data));
      }),
    );
    final itemsByName = {
      for (final payload in payloads) payload.name: payload.items,
    };
    final result = <CatalogAsset>[
      ..._readPoseAssets(
        itemsByName['poses'] ?? const [],
        itemsByName['depths'] ?? const [],
        assetBase,
      ),
      for (final payload in payloads)
        if (payload.name != 'poses' && payload.name != 'depths')
          ..._readItems(payload.name, payload.items, assetBase),
    ];
    return result;
  }

  @override
  Future<Uint8List> fetchImage(String url) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const FormatException('Catalog image is empty.');
    }
    return Uint8List.fromList(data);
  }

  String _assetBaseFromScript(String script) {
    // PoseWear's build step rewrites AH to the external image CDN when one is
    // configured. An empty AH means image paths are served by the site itself.
    final raw = _firstMatch(script, RegExp(r'''const AH=["']([^"']*)["']'''));
    if (raw == null || raw.isEmpty) return _site.toString();
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasAuthority) return _site.toString();
    return uri.toString().endsWith('/') ? uri.toString() : '${uri.toString()}/';
  }

  String? _firstMatch(String source, RegExp pattern) =>
      pattern.firstMatch(source)?.group(1);

  List<PoseWearCatalogItemDto> _itemsFromResponse(Object? response) {
    final decoded = response is String ? jsonDecode(response) : response;
    if (decoded is List<Object?>) {
      return [
        for (final raw in decoded)
          if (raw is Map<Object?, Object?>)
            PoseWearCatalogItemDto.fromJson(_stringKeyMap(raw)),
      ];
    }
    if (decoded is Map<Object?, Object?>) {
      return PoseWearCatalogManifestDto.fromJson(_stringKeyMap(decoded)).items;
    }
    throw const FormatException('Catalog data has an unexpected shape.');
  }

  Map<String, Object?> _stringKeyMap(Map<Object?, Object?> value) => {
    for (final entry in value.entries)
      if (entry.key is String) entry.key! as String: entry.value,
  };

  List<CatalogAsset> _readItems(
    String manifestName,
    List<PoseWearCatalogItemDto> rawItems,
    String assetBase,
  ) {
    final result = <CatalogAsset>[];
    for (final item in rawItems) {
      final kind = _kindFor(manifestName);
      final id = item.id;
      if (id == null || id.isEmpty) continue;

      final angles = <CatalogAngle>[
        for (final angle in item.angles)
          if (_firstNonEmpty([angle.thumbnail, angle.image]) != null &&
              _firstNonEmpty([angle.image, angle.thumbnail]) != null)
            CatalogAngle(
              titleZh: angle.titleZh ?? '正面',
              titleEn: angle.titleEn ?? 'Front',
              thumbnailUrl: _resolveAsset(
                _firstNonEmpty([angle.thumbnail, angle.image])!,
                assetBase,
              ),
              imageUrl: _resolveAsset(
                _firstNonEmpty([angle.image, angle.thumbnail])!,
                assetBase,
              ),
            ),
      ];
      final thumbnailPath = item.thumbnail;
      final imagePath = _firstNonEmpty([
        item.mediumImage,
        item.image,
        item.thumbnail,
      ]);
      if (thumbnailPath == null || imagePath == null) continue;

      final titleZh =
          _firstNonEmpty([item.titleZh, item.promptZh, item.titleJa]) ?? id;
      final titleEn =
          _firstNonEmpty([
            item.titleEn,
            item.titleEnShort,
            item.titleEnSnake,
            item.promptEn,
          ]) ??
          id;
      final promptZh =
          _firstNonEmpty([item.promptZh, item.promptZhAlternate]) ?? titleZh;
      final promptEn =
          _firstNonEmpty([item.promptEn, item.promptEnAlternate]) ?? titleEn;
      final adult = item.isAdult;
      final source = _sourceFor(kind);
      final author = kind == GalleryCategory.portrait
          ? '@agi_aibusi'
          : 'ギア / @giaaibusi';
      final license = kind == GalleryCategory.portrait
          ? 'CC0 1.0'
          : '未注明；再使用前需联系作者';
      final tags = <String>[
        ?item.category,
        ?item.line,
        ?item.section,
        ?item.length,
        ?item.hairStyle,
        if (item.isPopular) '热门',
        if (item.isFeatured) '精选',
        if (adult) '18+',
      ];
      result.add(
        CatalogAsset(
          id: '${kind.name}:$id',
          titleZh: titleZh,
          titleEn: titleEn,
          category: kind,
          categoryLabelZh: _categoryZh(kind),
          categoryLabelEn: _categoryEn(kind),
          promptZh: promptZh,
          promptEn: promptEn,
          thumbnailUrl: _resolveAsset(thumbnailPath, assetBase),
          imageUrl: _resolveAsset(imagePath, assetBase),
          sourceUrl: source,
          author: author,
          license: license,
          attribution: '$author · $source',
          isAdult: adult,
          gender: _genderFor(kind, '$titleZh $titleEn $promptZh $promptEn'),
          portraitSection: item.section,
          portraitHairLength: item.length,
          portraitHairStyle: item.hairStyle,
          isPopular: item.isPopular,
          isFeatured: item.isFeatured,
          tags: tags,
          angles: angles,
        ),
      );
    }
    return result;
  }

  List<CatalogAsset> _readPoseAssets(
    List<PoseWearCatalogItemDto> modelItems,
    List<PoseWearCatalogItemDto> depthItems,
    String assetBase,
  ) {
    final modelById = <String, PoseWearCatalogItemDto>{};
    for (final item in modelItems) {
      final id = _firstNonEmpty([item.id]);
      if (id != null) modelById[id] = item;
    }
    final depthById = <String, PoseWearCatalogItemDto>{};
    for (final item in depthItems) {
      final id = _firstNonEmpty([item.id]);
      if (id != null) depthById[id] = item;
    }
    final ids = <String>{
      ...modelById.keys,
      ...depthById.keys,
    }.toList(growable: false)..sort();
    final assets = <CatalogAsset>[];
    for (final id in ids) {
      final modelItem = modelById[id];
      final depthItem = depthById[id];
      final metadata = modelItem ?? depthItem!;
      final modelMedia = modelItem == null
          ? null
          : _readPoseMedia(modelItem, assetBase);
      final depthMedia = depthItem == null
          ? null
          : _readPoseMedia(depthItem, assetBase);
      final defaultMedia = modelMedia ?? depthMedia;
      if (defaultMedia == null) continue;

      final titleZh =
          _firstNonEmpty([
            metadata.promptZh,
            metadata.titleZh,
            metadata.titleJa,
          ]) ??
          id;
      final titleEn =
          _firstNonEmpty([
            metadata.promptEn,
            metadata.titleEn,
            metadata.titleEnShort,
            metadata.titleEnSnake,
          ]) ??
          id;
      final line = _firstNonEmpty([metadata.line]);
      final category = _firstNonEmpty([metadata.category]);
      final adult = const {'全身·性感', '双人互动'}.contains(line);
      final source = _sourceFor(GalleryCategory.pose);
      const author = 'ギア / @giaaibusi';
      const license = '未注明；再使用前需联系作者';
      final mediaByRender = <CatalogPoseRenderMode, CatalogPoseMedia>{};
      if (modelMedia != null) {
        mediaByRender[CatalogPoseRenderMode.model] = modelMedia;
      }
      if (depthMedia != null) {
        mediaByRender[CatalogPoseRenderMode.depth] = depthMedia;
      }
      assets.add(
        CatalogAsset(
          id: 'pose:$id',
          titleZh: titleZh,
          titleEn: titleEn,
          category: GalleryCategory.pose,
          categoryLabelZh: _categoryZh(GalleryCategory.pose),
          categoryLabelEn: _categoryEn(GalleryCategory.pose),
          promptZh: titleZh,
          promptEn: titleEn,
          thumbnailUrl: defaultMedia.thumbnailUrl,
          imageUrl: defaultMedia.imageUrl,
          sourceUrl: source,
          author: author,
          license: license,
          attribution: '$author · $source',
          isAdult: adult,
          poseNumber: metadata.number,
          poseLine: line,
          poseCategory: category,
          poseMediaByRender: mediaByRender,
          tags: [?line, ?category, if (adult) '18+'],
          angles: defaultMedia.angles,
        ),
      );
    }
    return assets;
  }

  CatalogPoseMedia? _readPoseMedia(
    PoseWearCatalogItemDto item,
    String assetBase,
  ) {
    final angles = <CatalogAngle>[
      for (final angle in item.angles)
        if (_firstNonEmpty([angle.thumbnail, angle.image]) != null &&
            _firstNonEmpty([angle.image, angle.thumbnail]) != null)
          CatalogAngle(
            titleZh: angle.titleZh ?? '正面',
            titleEn: angle.titleEn ?? 'Front',
            thumbnailUrl: _resolveAsset(
              _firstNonEmpty([angle.thumbnail, angle.image])!,
              assetBase,
            ),
            imageUrl: _resolveAsset(
              _firstNonEmpty([angle.image, angle.thumbnail])!,
              assetBase,
            ),
          ),
    ];
    if (angles.isEmpty) return null;
    return CatalogPoseMedia(
      thumbnailUrl: angles.first.thumbnailUrl,
      imageUrl: angles.first.imageUrl,
      angles: angles,
    );
  }

  String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  String _resolveAsset(String path, String assetBase) {
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasAuthority) return uri.toString();
    return Uri.parse(assetBase).resolve(path).toString();
  }

  GalleryCategory _kindFor(String name) => switch (name) {
    'poses' => GalleryCategory.pose,
    'depths' => GalleryCategory.deepPose,
    'costumes' => GalleryCategory.outfit,
    'anime' => GalleryCategory.animated,
    'portraits' => GalleryCategory.portrait,
    _ => GalleryCategory.pose,
  };

  String _sourceFor(GalleryCategory category) => switch (category) {
    GalleryCategory.pose => 'https://ai-pose-gallery.pages.dev/',
    GalleryCategory.deepPose => 'https://ai-pose-depth-gallery.pages.dev/',
    GalleryCategory.outfit => 'https://ai-costume-gallery.pages.dev/',
    GalleryCategory.animated => 'https://ai-costume-anime-gallery.pages.dev/',
    GalleryCategory.portrait => 'https://ai-portrait-gallery.pages.dev/',
    GalleryCategory.all => 'https://posewear.pages.dev/',
  };

  String _categoryZh(GalleryCategory category) => switch (category) {
    GalleryCategory.pose => '姿势',
    GalleryCategory.deepPose => '深度姿势',
    GalleryCategory.outfit => '服装',
    GalleryCategory.animated => '动态服装',
    GalleryCategory.portrait => '人像',
    GalleryCategory.all => '全部',
  };

  String _categoryEn(GalleryCategory category) => switch (category) {
    GalleryCategory.pose => 'Poses',
    GalleryCategory.deepPose => 'Depth poses',
    GalleryCategory.outfit => 'Outfits',
    GalleryCategory.animated => 'Animated outfits',
    GalleryCategory.portrait => 'Portraits',
    GalleryCategory.all => 'All',
  };

  CatalogGender _genderFor(GalleryCategory category, String value) {
    if (category != GalleryCategory.outfit &&
        category != GalleryCategory.animated) {
      return CatalogGender.unspecified;
    }
    final text = value.toLowerCase();
    if (text.contains('女性') ||
        text.contains('女士') ||
        text.contains('女装') ||
        RegExp(r'\b(women|woman|female|ladies|lady|girls?)\b').hasMatch(text)) {
      return CatalogGender.female;
    }
    if (text.contains('男性') ||
        text.contains('男士') ||
        text.contains('男装') ||
        RegExp(r'\b(men|man|male|gentlemen?)\b').hasMatch(text)) {
      return CatalogGender.male;
    }
    return switch (category) {
      GalleryCategory.outfit ||
      GalleryCategory.animated => CatalogGender.female,
      _ => CatalogGender.unspecified,
    };
  }
}
