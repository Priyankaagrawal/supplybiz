// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_banner_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryBannerList _$CategoryBannerListFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CategoryBannerList',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'categoryId',
            'categoryCode',
            'categoryName',
            'banners'
          ],
        );
        final val = CategoryBannerList(
          categoryId: $checkedConvert('categoryId', (v) => v as String),
          categoryCode: $checkedConvert('categoryCode', (v) => v as String),
          categoryName: $checkedConvert('categoryName', (v) => v as String),
          banners: $checkedConvert(
              'banners',
              (v) => (v as List<dynamic>)
                  .map(
                      (e) => CategoryBanner.fromJson(e as Map<String, dynamic>))
                  .toList()),
        );
        return val;
      },
    );

Map<String, dynamic> _$CategoryBannerListToJson(CategoryBannerList instance) =>
    <String, dynamic>{
      'categoryId': instance.categoryId,
      'categoryCode': instance.categoryCode,
      'categoryName': instance.categoryName,
      'banners': instance.banners.map((e) => e.toJson()).toList(),
    };
