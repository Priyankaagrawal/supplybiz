//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/category_banner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_banner_list.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CategoryBannerList {
  /// Returns a new [CategoryBannerList] instance.
  CategoryBannerList({
    required this.categoryId,
    required this.categoryCode,
    required this.categoryName,
    required this.banners,
  });

  @JsonKey(
    name: r'categoryId',
    required: true,
    includeIfNull: false,
  )
  final String categoryId;

  @JsonKey(
    name: r'categoryCode',
    required: true,
    includeIfNull: false,
  )
  final String categoryCode;

  @JsonKey(
    name: r'categoryName',
    required: true,
    includeIfNull: false,
  )
  final String categoryName;

  @JsonKey(
    name: r'banners',
    required: true,
    includeIfNull: false,
  )
  final List<CategoryBanner> banners;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryBannerList &&
          other.categoryId == categoryId &&
          other.categoryCode == categoryCode &&
          other.categoryName == categoryName &&
          other.banners == banners;

  @override
  int get hashCode =>
      categoryId.hashCode +
      categoryCode.hashCode +
      categoryName.hashCode +
      banners.hashCode;

  factory CategoryBannerList.fromJson(Map<String, dynamic> json) =>
      _$CategoryBannerListFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryBannerListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
