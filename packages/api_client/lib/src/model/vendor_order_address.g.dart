// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_order_address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOrderAddress _$VendorOrderAddressFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorOrderAddress',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'label',
            'line1',
            'line2',
            'city',
            'state',
            'pincode',
            'latitude',
            'longitude'
          ],
        );
        final val = VendorOrderAddress(
          label: $checkedConvert('label', (v) => v as String),
          line1: $checkedConvert('line1', (v) => v as String),
          line2: $checkedConvert('line2', (v) => v as String),
          landmark: $checkedConvert('landmark', (v) => v as String?),
          city: $checkedConvert('city', (v) => v as String),
          state: $checkedConvert('state', (v) => v as String),
          pincode: $checkedConvert('pincode', (v) => v as String),
          latitude: $checkedConvert('latitude', (v) => v as num),
          longitude: $checkedConvert('longitude', (v) => v as num),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorOrderAddressToJson(VendorOrderAddress instance) =>
    <String, dynamic>{
      'label': instance.label,
      'line1': instance.line1,
      'line2': instance.line2,
      if (instance.landmark case final value?) 'landmark': value,
      'city': instance.city,
      'state': instance.state,
      'pincode': instance.pincode,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };
