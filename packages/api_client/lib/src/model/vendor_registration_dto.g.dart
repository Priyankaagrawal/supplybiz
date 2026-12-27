// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_registration_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorRegistrationDto _$VendorRegistrationDtoFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorRegistrationDto',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'categoryId',
            'ownerName',
            'businessName',
            'addressLine',
            'city',
            'pincode',
            'state',
            'latitude',
            'longitude'
          ],
        );
        final val = VendorRegistrationDto(
          categoryId: $checkedConvert('categoryId', (v) => v as String),
          ownerName: $checkedConvert('ownerName', (v) => v as String),
          businessName: $checkedConvert('businessName', (v) => v as String),
          addressLine: $checkedConvert('addressLine', (v) => v as String),
          city: $checkedConvert('city', (v) => v as String),
          pincode: $checkedConvert('pincode', (v) => v as String),
          state: $checkedConvert('state', (v) => v as String),
          latitude: $checkedConvert('latitude', (v) => v as num),
          longitude: $checkedConvert('longitude', (v) => v as num),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorRegistrationDtoToJson(
        VendorRegistrationDto instance) =>
    <String, dynamic>{
      'categoryId': instance.categoryId,
      'ownerName': instance.ownerName,
      'businessName': instance.businessName,
      'addressLine': instance.addressLine,
      'city': instance.city,
      'pincode': instance.pincode,
      'state': instance.state,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };
