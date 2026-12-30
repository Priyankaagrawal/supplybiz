// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner_settings_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannerSettingsInput _$BannerSettingsInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'BannerSettingsInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['active', 'useDefault', 'altText'],
        );
        final val = BannerSettingsInput(
          active: $checkedConvert('active', (v) => v as bool),
          useDefault: $checkedConvert('useDefault', (v) => v as bool),
          altText: $checkedConvert('altText', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$BannerSettingsInputToJson(
        BannerSettingsInput instance) =>
    <String, dynamic>{
      'active': instance.active,
      'useDefault': instance.useDefault,
      'altText': instance.altText,
    };
