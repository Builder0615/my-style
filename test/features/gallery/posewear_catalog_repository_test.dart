import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posewear/features/gallery/data/posewear_catalog_repository.dart';
import 'package:posewear/features/gallery/domain/catalog_asset.dart';

void main() {
  test('merges PoseWear mannequin and depth rows by pose id', () async {
    final adapter = _PoseWearHttpAdapter();
    final repository = PoseWearCatalogRepository(
      Dio()..httpClientAdapter = adapter,
    );

    final assets = await repository.fetchAssets();

    expect(assets, hasLength(3));
    final pose = assets.singleWhere((asset) => asset.id == 'pose:P001');
    expect(pose.category, GalleryCategory.pose);
    expect(pose.poseLine, '全身·标准');
    expect(pose.poseCategory, '站姿');
    expect(pose.poseNumber, 'P001');
    expect(pose.isAdult, isFalse);
    expect(
      pose.poseMediaByRender[CatalogPoseRenderMode.model]?.imageUrl,
      'https://images.example.com/i/model.webp',
    );
    expect(
      pose.poseMediaByRender[CatalogPoseRenderMode.depth]?.imageUrl,
      'https://images.example.com/i/depth.webp',
    );

    final adultPose = assets.singleWhere((asset) => asset.id == 'pose:P002');
    expect(adultPose.isAdult, isTrue);
    expect(adultPose.poseLine, '双人互动');

    final portrait = assets.singleWhere(
      (asset) => asset.category == GalleryCategory.portrait,
    );
    expect(portrait.portraitSection, '正脸');
    expect(portrait.portraitHairLength, '短发');
    expect(portrait.portraitHairStyle, '标准基础款');
    expect(portrait.isPopular, isTrue);
    expect(portrait.isFeatured, isFalse);
  });
}

class _PoseWearHttpAdapter implements HttpClientAdapter {
  static const _home = '''
<!doctype html><script src="/assets/app.abcdef12.js"></script>
''';

  static const _script = '''
const AH="https://images.example.com/";
const poses="/assets/poses.aaaaaaaa.json";
const depths="/assets/depths.bbbbbbbb.json";
const portraits="/assets/portraits.cccccccc.json";
''';

  static final _poses = jsonEncode([
    _poseItem(
      id: 'P001',
      line: '全身·标准',
      category: '站姿',
      image: 'i/model.webp',
      thumb: 't/model.webp',
    ),
    _poseItem(
      id: 'P002',
      line: '双人互动',
      category: '贴脸',
      image: 'i/adult-model.webp',
      thumb: 't/adult-model.webp',
    ),
  ]);

  static final _depths = jsonEncode({
    'items': [
      _poseItem(
        id: 'P001',
        line: '全身·标准',
        category: '站姿',
        image: 'i/depth.webp',
        thumb: 't/depth.webp',
      ),
      _poseItem(
        id: 'P002',
        line: '双人互动',
        category: '贴脸',
        image: 'i/adult-depth.webp',
        thumb: 't/adult-depth.webp',
      ),
    ],
  });

  static final _portraits = jsonEncode([
    {
      'id': 'portrait-1',
      'no': 'F001',
      'sec': '正脸',
      'len': '短发',
      'st': '标准基础款',
      'ti': '短发 · 正脸',
      'zh': '短发正脸人像参考',
      'en': 'Short hair front portrait reference',
      't': 'r/t/portrait-1.webp',
      'm': 'r/m/portrait-1.webp',
      'i': 'r/m/portrait-1.webp',
      'rk': 1,
      'rc': 0,
    },
  ]);

  static Map<String, Object?> _poseItem({
    required String id,
    required String line,
    required String category,
    required String image,
    required String thumb,
  }) => {
    'id': id,
    'no': id,
    'line': line,
    'cat': category,
    'zh': '姿势 $id',
    'en': 'Pose $id',
    'angles': [
      {'zh': '正面', 'en': 'front view', 't': thumb, 'i': image},
    ],
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    final response = switch (path) {
      '/' => _home,
      '/assets/app.abcdef12.js' => _script,
      '/assets/poses.aaaaaaaa.json' => _poses,
      '/assets/depths.bbbbbbbb.json' => _depths,
      '/assets/portraits.cccccccc.json' => _portraits,
      _ => throw StateError('Unexpected catalog URL: ${options.uri}'),
    };
    return ResponseBody.fromString(
      response,
      200,
      headers: {
        Headers.contentTypeHeader: [
          path.endsWith('.js') || path == '/'
              ? 'text/html; charset=utf-8'
              : 'application/json; charset=utf-8',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
