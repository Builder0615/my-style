import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posewear/features/gallery/data/ai_costume_catalog_repository.dart';
import 'package:posewear/features/gallery/domain/catalog_asset.dart';

void main() {
  test(
    'maps AI Costume entries to menswear outfits with public raw URLs',
    () async {
      final adapter = _FakeHttpAdapter(
        jsonEncode({
          'total': 1,
          'items': [
            {
              'id': 'MEN-SPR-0001',
              'gender': '男装',
              'cat': '春',
              'kw': '男装 春 海军蓝棉质哈灵顿短夹克 米白牛津纺衬衫',
              'thumb': '/media/men/thumb/MEN-SPR-0001.webp',
              'orig': '/download/men/orig/MEN-SPR-0001.png',
              'kwLocales': {
                'en': [
                  'Menswear',
                  'Spring',
                  'navy cotton Harrington jacket',
                  'off white Oxford shirt',
                ],
              },
            },
          ],
        }),
      );
      final repository = AiCostumeCatalogRepository(
        Dio()..httpClientAdapter = adapter,
      );

      final assets = await repository.fetchAssets();

      expect(assets, hasLength(1));
      final asset = assets.single;
      expect(asset.category, GalleryCategory.outfit);
      expect(asset.gender, CatalogGender.male);
      expect(asset.tags, containsAll(['男装', 'Menswear', '春', 'Spring']));
      expect(asset.imageMayBeSentToProvider, isFalse);
      expect(
        asset.thumbnailUrl,
        'https://raw.githubusercontent.com/lwmxiaobei/ai-costume/main/output/menswear-1200/thumbs/%E6%98%A5/MEN-SPR-0001.webp',
      );
      expect(
        asset.imageUrl,
        'https://raw.githubusercontent.com/lwmxiaobei/ai-costume/main/output/menswear-1200/images/%E6%98%A5/MEN-SPR-0001.png',
      );
    },
  );
}

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.body);

  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}
