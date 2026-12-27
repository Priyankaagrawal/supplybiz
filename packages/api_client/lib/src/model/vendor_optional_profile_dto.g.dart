// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_optional_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOptionalProfileDto _$VendorOptionalProfileDtoFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorOptionalProfileDto',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'expectedUpdatedAt',
            'ownerName',
            'shopPhotoMediaId'
          ],
        );
        final val = VendorOptionalProfileDto(
          expectedUpdatedAt: $checkedConvert(
              'expectedUpdatedAt', (v) => DateTime.parse(v as String)),
          ownerName: $checkedConvert('ownerName', (v) => v as String),
          shopPhotoMediaId:
              $checkedConvert('shopPhotoMediaId', (v) => v as String?),
          bank: $checkedConvert(
              'bank',
              (v) => v == null
                  ? null
                  : VendorBankProfileDto.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorOptionalProfileDtoToJson(
        VendorOptionalProfileDto instance) =>
    <String, dynamic>{
      'expectedUpdatedAt': instance.expectedUpdatedAt.toIso8601String(),
      'ownerName': instance.ownerName,
      'shopPhotoMediaId': instance.shopPhotoMediaId,
      if (instance.bank?.toJson() case final value?) 'bank': value,
    };
