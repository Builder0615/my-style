/// Plain mannequin and depth-map renders use the same PoseWear pose entry.
enum PoseRenderFilter { model, depth }

/// A filter choice with metadata-derived count.
///
/// `value == null` represents the "all" option.
class LibraryFilterOption {
  const LibraryFilterOption({
    required this.value,
    required this.labelZh,
    required this.labelEn,
    required this.count,
    this.isAdult = false,
  });

  final String? value;
  final String labelZh;
  final String labelEn;
  final int count;
  final bool isAdult;
}

/// Outfit categories exposed by PoseWear or AI Costume `cat` metadata.
enum OutfitCategoryFilter {
  spring,
  summer,
  autumn,
  winter,
  underwear,
  party,
  swimwear,
  sexy,
}
