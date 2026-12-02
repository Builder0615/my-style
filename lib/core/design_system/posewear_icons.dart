import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';

import '../../gen/assets.gen.dart';

export '../../gen/assets.gen.dart' show AssetGenImage, Assets, SvgGenImage;

class PoseWearBrandMark extends StatelessWidget {
  const PoseWearBrandMark({this.size = 44, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExtendedImage.asset(
    Assets.icons.appMark.path,
    width: size,
    height: size,
    fit: BoxFit.contain,
    cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
    cacheHeight: (size * MediaQuery.devicePixelRatioOf(context)).round(),
    filterQuality: FilterQuality.high,
    excludeFromSemantics: true,
  );
}

class PoseWearGlyph extends StatelessWidget {
  const PoseWearGlyph(this.asset, {this.size = 20, this.color, super.key});

  final AssetGenImage asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final pixelSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ExtendedImage.asset(
      asset.path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      cacheWidth: pixelSize,
      cacheHeight: pixelSize,
      filterQuality: FilterQuality.high,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    );
  }
}

/// Displays a full-color ImageGen illustration from a FlutterGen asset.
class PoseWearArtwork extends StatelessWidget {
  const PoseWearArtwork({
    required this.asset,
    this.size = 64,
    this.width,
    this.height,
    super.key,
  });

  final AssetGenImage asset;
  final double size;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final renderWidth = width ?? size;
    final renderHeight = height ?? size;
    final pixelScale = MediaQuery.devicePixelRatioOf(context);
    return ExtendedImage.asset(
      asset.path,
      width: renderWidth,
      height: renderHeight,
      fit: BoxFit.contain,
      cacheWidth: (renderWidth * pixelScale).round(),
      cacheHeight: (renderHeight * pixelScale).round(),
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
  }
}

class PoseWearIconButton extends StatelessWidget {
  const PoseWearIconButton({
    required this.asset,
    required this.semanticLabel,
    required this.onPressed,
    this.color,
    this.iconSize = 22,
    this.heroTag,
    super.key,
  });

  final AssetGenImage asset;
  final String semanticLabel;
  final VoidCallback onPressed;
  final Color? color;
  final double iconSize;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final glyph = PoseWearGlyph(asset, size: iconSize, color: color);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Center(
              child: heroTag == null
                  ? glyph
                  : Hero(tag: heroTag!, child: glyph),
            ),
          ),
        ),
      ),
    );
  }
}
