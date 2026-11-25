import 'dart:typed_data';

import 'package:logger/logger.dart';

import '../domain/catalog_asset.dart';
import 'catalog_repository.dart';

class CatalogRepositorySource {
  const CatalogRepositorySource({required this.name, required this.repository});

  final String name;
  final CatalogRepository repository;
}

/// Merges independent catalogs so one temporarily unavailable source does not
/// hide assets loaded successfully from another source.
class CombinedCatalogRepository implements CatalogRepository {
  const CombinedCatalogRepository({
    required this.sources,
    required this.imageRepository,
    required this.logger,
  });

  final List<CatalogRepositorySource> sources;
  final CatalogRepository imageRepository;
  final Logger logger;

  @override
  Future<List<CatalogAsset>> fetchAssets() async {
    final outcomes = await Future.wait(
      sources.map((source) async {
        try {
          return _CatalogSourceOutcome(
            source: source,
            assets: await source.repository.fetchAssets(),
          );
        } catch (error) {
          return _CatalogSourceOutcome(source: source, error: error);
        }
      }),
    );

    final assets = <CatalogAsset>[];
    final failures = <({String source, Object error})>[];
    var succeeded = 0;
    for (final outcome in outcomes) {
      final error = outcome.error;
      if (error != null) {
        failures.add((source: outcome.source.name, error: error));
        continue;
      }
      succeeded++;
      assets.addAll(outcome.assets ?? const <CatalogAsset>[]);
    }

    for (final failure in failures) {
      logger.w(
        () =>
            '[CombinedCatalogRepository] Catalog source unavailable source=${failure.source} error=${failure.error.runtimeType}',
      );
    }
    if (succeeded == 0 && failures.isNotEmpty) {
      throw const FormatException('All catalog sources are unavailable.');
    }
    return assets;
  }

  @override
  Future<Uint8List> fetchImage(String url) => imageRepository.fetchImage(url);
}

class _CatalogSourceOutcome {
  const _CatalogSourceOutcome({required this.source, this.assets, this.error});

  final CatalogRepositorySource source;
  final List<CatalogAsset>? assets;
  final Object? error;
}
