//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/banner_crop.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_banner_image.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CategoryBannerImage {
  /// Returns a new [CategoryBannerImage] instance.
  CategoryBannerImage({
    required this.source_,
    required this.revision,
    required this.width,
    required this.height,
    required this.crop,
    required this.altText,
  });

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
  )
  final CategoryBannerImageSource_Enum source_;

  @JsonKey(
    name: r'revision',
    required: true,
    includeIfNull: false,
  )
  final String revision;

  @JsonKey(
    name: r'width',
    required: true,
    includeIfNull: false,
  )
  final num width;

  @JsonKey(
    name: r'height',
    required: true,
    includeIfNull: false,
  )
  final num height;

  @JsonKey(
    name: r'crop',
    required: true,
    includeIfNull: false,
  )
  final BannerCrop crop;

  @JsonKey(
    name: r'altText',
    required: true,
    includeIfNull: false,
  )
  final String altText;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryBannerImage &&
          other.source_ == source_ &&
          other.revision == revision &&
          other.width == width &&
          other.height == height &&
          other.crop == crop &&
          other.altText == altText;

  @override
  int get hashCode =>
      source_.hashCode +
      revision.hashCode +
      width.hashCode +
      height.hashCode +
      crop.hashCode +
      altText.hashCode;

  factory CategoryBannerImage.fromJson(Map<String, dynamic> json) =>
      _$CategoryBannerImageFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryBannerImageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CategoryBannerImageSource_Enum {
  @JsonValue(r'DEFAULT')
  DEFAULT(r'DEFAULT'),
  @JsonValue(r'UPLOAD')
  UPLOAD(r'UPLOAD');

  const CategoryBannerImageSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
