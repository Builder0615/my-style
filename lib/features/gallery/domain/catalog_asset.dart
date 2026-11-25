import 'package:get/get.dart';

enum GalleryCategory { all, pose, deepPose, outfit, animated, portrait }

enum CatalogGender { female, male, unspecified }

class CatalogAngle {
  const CatalogAngle({
    required this.titleZh,
    required this.titleEn,
    required this.thumbnailUrl,
    required this.imageUrl,
  });

  final String titleZh;
  final String titleEn;
  final String thumbnailUrl;
  final String imageUrl;

  String get title => Get.locale?.languageCode == 'en' ? titleEn : titleZh;
}

class CatalogAsset {
  const CatalogAsset({
    required this.id,
    required this.titleZh,
    required this.titleEn,
    required this.category,
    required this.categoryLabelZh,
    required this.categoryLabelEn,
    required this.promptZh,
    required this.promptEn,
    required this.thumbnailUrl,
    required this.imageUrl,
    required this.sourceUrl,
    required this.author,
    required this.license,
    required this.attribution,
    required this.isAdult,
    this.gender = CatalogGender.unspecified,
    this.imageMayBeSentToProvider = true,
    this.tags = const [],
    this.angles = const [],
  });

  final String id;
  final String titleZh;
  final String titleEn;
  final GalleryCategory category;
  final String categoryLabelZh;
  final String categoryLabelEn;
  final String promptZh;
  final String promptEn;
  final String thumbnailUrl;
  final String imageUrl;
  final String sourceUrl;
  final String author;
  final String license;
  final String attribution;
  final bool isAdult;
  final CatalogGender gender;

  /// Whether this catalog image may be sent to a configured generation
  /// provider. Text descriptions remain available when this is false.
  final bool imageMayBeSentToProvider;

  final List<String> tags;
  final List<CatalogAngle> angles;

  String get title => Get.locale?.languageCode == 'en' ? titleEn : titleZh;
  String get prompt => Get.locale?.languageCode == 'en' ? promptEn : promptZh;
  String get categoryLabel =>
      Get.locale?.languageCode == 'en' ? categoryLabelEn : categoryLabelZh;
}
