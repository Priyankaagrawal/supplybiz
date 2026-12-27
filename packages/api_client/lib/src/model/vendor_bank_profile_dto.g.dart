// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_bank_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorBankProfileDto _$VendorBankProfileDtoFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorBankProfileDto',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'holderName',
            'bankName',
            'accountNumber',
            'accountNumberConfirmation',
            'ifsc'
          ],
        );
        final val = VendorBankProfileDto(
          holderName: $checkedConvert('holderName', (v) => v as String),
          bankName: $checkedConvert('bankName', (v) => v as String),
          accountNumber: $checkedConvert('accountNumber', (v) => v as String),
          accountNumberConfirmation:
              $checkedConvert('accountNumberConfirmation', (v) => v as String),
          ifsc: $checkedConvert('ifsc', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorBankProfileDtoToJson(
        VendorBankProfileDto instance) =>
    <String, dynamic>{
      'holderName': instance.holderName,
      'bankName': instance.bankName,
      'accountNumber': instance.accountNumber,
      'accountNumberConfirmation': instance.accountNumberConfirmation,
      'ifsc': instance.ifsc,
    };
