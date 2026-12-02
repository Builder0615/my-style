import 'dart:typed_data';

import 'catalog_asset.dart';

abstract interface class CatalogRepository {
  Future<List<CatalogAsset>> fetchAssets();
  Future<Uint8List> fetchImage(String url);
}
