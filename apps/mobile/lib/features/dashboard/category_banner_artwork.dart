import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';

/// Display the approved image region without modifying the original artwork.
class CategoryBannerArtwork extends StatelessWidget {
  const CategoryBannerArtwork(
      {required this.image, required this.bytes, super.key});
  final CategoryBannerImage image;
  final Uint8List bytes;
  @override
  Widget build(BuildContext context) {
    final crop = image.crop;
    final width = image.width.toDouble(), height = image.height.toDouble();
    if (crop.width <= 0 ||
        crop.height <= 0 ||
        crop.x < 0 ||
        crop.y < 0 ||
        crop.x + crop.width > width ||
        crop.y + crop.height > height) {
      return const SizedBox.shrink();
    }
    return Semantics(
        image: true,
        label: image.altText,
        child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
                width: crop.width.toDouble(),
                height: crop.height.toDouble(),
                child: ClipRect(
                    child: OverflowBox(
                        alignment: Alignment.topLeft,
                        minWidth: width,
                        maxWidth: width,
                        minHeight: height,
                        maxHeight: height,
                        child: Transform.translate(
                            offset:
                                Offset(-crop.x.toDouble(), -crop.y.toDouble()),
                            child: Image.memory(bytes,
                                width: width,
                                height: height,
                                fit: BoxFit.fill,
                                excludeFromSemantics: true,
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox.shrink())))))));
  }
}

class CategoryPromotionBanner extends StatelessWidget {
  const CategoryPromotionBanner(
      {required this.image, required this.bytes, super.key});
  final CategoryBannerImage image;
  final Uint8List bytes;
  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                    aspectRatio: image.crop.width / image.crop.height,
                    child: CategoryBannerArtwork(image: image, bytes: bytes))),
            if (MediaQuery.textScalerOf(context).scale(14) > 21)
              ExcludeSemantics(
                  child: Text(image.altText,
                      style: Theme.of(context).textTheme.bodySmall)),
          ]);
}
