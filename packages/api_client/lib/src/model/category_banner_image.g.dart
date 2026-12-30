// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_banner_image.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryBannerImage _$CategoryBannerImageFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CategoryBannerImage',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'source',
            'revision',
            'width',
            'height',
            'crop',
            'altText'
          ],
        );
        final val = CategoryBannerImage(
          source_: $checkedConvert('source',
              (v) => $enumDecode(_$CategoryBannerImageSource_EnumEnumMap, v)),
          revision: $checkedConvert('revision', (v) => v as String),
          width: $checkedConvert('width', (v) => v as num),
          height: $checkedConvert('height', (v) => v as num),
          crop: $checkedConvert(
              'crop', (v) => BannerCrop.fromJson(v as Map<String, dynamic>)),
          altText: $checkedConvert('altText', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'source_': 'source'},
    );

Map<String, dynamic> _$CategoryBannerImageToJson(
        CategoryBannerImage instance) =>
    <String, dynamic>{
      'source': _$CategoryBannerImageSource_EnumEnumMap[instance.source_]!,
      'revision': instance.revision,
      'width': instance.width,
      'height': instance.height,
      'crop': instance.crop.toJson(),
      'altText': instance.altText,
    };

const _$CategoryBannerImageSource_EnumEnumMap = {
  CategoryBannerImageSource_Enum.DEFAULT: 'DEFAULT',
  CategoryBannerImageSource_Enum.UPLOAD: 'UPLOAD',
};
