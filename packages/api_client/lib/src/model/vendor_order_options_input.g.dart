// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_order_options_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOrderOptionsInput _$VendorOrderOptionsInputFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorOrderOptionsInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['vendorCustomerId', 'address'],
        );
        final val = VendorOrderOptionsInput(
          vendorCustomerId:
              $checkedConvert('vendorCustomerId', (v) => v as String),
          address: $checkedConvert('address',
              (v) => VendorOrderAddress.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorOrderOptionsInputToJson(
        VendorOrderOptionsInput instance) =>
    <String, dynamic>{
      'vendorCustomerId': instance.vendorCustomerId,
      'address': instance.address.toJson(),
    };
