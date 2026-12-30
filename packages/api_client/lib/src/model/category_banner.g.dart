// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_banner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryBanner _$CategoryBannerFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CategoryBanner',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['slot', 'active', 'image', 'hasDefault'],
        );
        final val = CategoryBanner(
          slot: $checkedConvert(
              'slot', (v) => $enumDecode(_$CategoryBannerSlotEnumEnumMap, v)),
          active: $checkedConvert('active', (v) => v as bool),
          image: $checkedConvert(
              'image',
              (v) => v == null
                  ? null
                  : CategoryBannerImage.fromJson(v as Map<String, dynamic>)),
          hasDefault: $checkedConvert('hasDefault', (v) => v as bool),
        );
        return val;
      },
    );

Map<String, dynamic> _$CategoryBannerToJson(CategoryBanner instance) =>
    <String, dynamic>{
      'slot': _$CategoryBannerSlotEnumEnumMap[instance.slot]!,
      'active': instance.active,
      'image': instance.image?.toJson(),
      'hasDefault': instance.hasDefault,
    };

const _$CategoryBannerSlotEnumEnumMap = {
  CategoryBannerSlotEnum.WELCOME: 'WELCOME',
  CategoryBannerSlotEnum.PROMOTION: 'PROMOTION',
};
