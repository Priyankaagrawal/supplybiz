//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/category_banner_image.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_banner.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CategoryBanner {
  /// Returns a new [CategoryBanner] instance.
  CategoryBanner({
    required this.slot,
    required this.active,
    required this.image,
    required this.hasDefault,
  });

  @JsonKey(
    name: r'slot',
    required: true,
    includeIfNull: false,
  )
  final CategoryBannerSlotEnum slot;

  @JsonKey(
    name: r'active',
    required: true,
    includeIfNull: false,
  )
  final bool active;

  @JsonKey(
    name: r'image',
    required: true,
    includeIfNull: true,
  )
  final CategoryBannerImage? image;

  @JsonKey(
    name: r'hasDefault',
    required: true,
    includeIfNull: false,
  )
  final bool hasDefault;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryBanner &&
          other.slot == slot &&
          other.active == active &&
          other.image == image &&
          other.hasDefault == hasDefault;

  @override
  int get hashCode =>
      slot.hashCode +
      active.hashCode +
      (image == null ? 0 : image.hashCode) +
      hasDefault.hashCode;

  factory CategoryBanner.fromJson(Map<String, dynamic> json) =>
      _$CategoryBannerFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryBannerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CategoryBannerSlotEnum {
  @JsonValue(r'WELCOME')
  WELCOME(r'WELCOME'),
  @JsonValue(r'PROMOTION')
  PROMOTION(r'PROMOTION');

  const CategoryBannerSlotEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
