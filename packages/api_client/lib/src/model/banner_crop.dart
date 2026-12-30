//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'banner_crop.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BannerCrop {
  /// Returns a new [BannerCrop] instance.
  BannerCrop({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  @JsonKey(
    name: r'x',
    required: true,
    includeIfNull: false,
  )
  final num x;

  @JsonKey(
    name: r'y',
    required: true,
    includeIfNull: false,
  )
  final num y;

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BannerCrop &&
          other.x == x &&
          other.y == y &&
          other.width == width &&
          other.height == height;

  @override
  int get hashCode =>
      x.hashCode + y.hashCode + width.hashCode + height.hashCode;

  factory BannerCrop.fromJson(Map<String, dynamic> json) =>
      _$BannerCropFromJson(json);

  Map<String, dynamic> toJson() => _$BannerCropToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
