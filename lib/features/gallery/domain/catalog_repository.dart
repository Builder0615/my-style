import 'dart:typed_data';

import 'catalog_asset.dart';

abstract interface class CatalogRepository {
  Future<List<CatalogAsset>> fetchAssets();
  Future<Uint8List> fetchImage(String url);
}

abstract interface class CatalogStateRepository {
  Future<Set<String>> loadFavorites();
  Future<List<String>> loadRecentIds();
  Future<void> saveFavorites(Set<String> ids);
  Future<void> saveRecentIds(List<String> ids);
}
