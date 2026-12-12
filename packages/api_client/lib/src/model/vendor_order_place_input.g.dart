// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_order_place_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOrderPlaceInput _$VendorOrderPlaceInputFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorOrderPlaceInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'deliveryDate',
            'timeSlot',
            'paymentMode',
            'items',
            'expectedTotalPaise',
            'vendorCustomerId',
            'address'
          ],
        );
        final val = VendorOrderPlaceInput(
          deliveryDate: $checkedConvert(
              'deliveryDate', (v) => DateTime.parse(v as String)),
          timeSlot: $checkedConvert('timeSlot', (v) => v as String),
          paymentMode: $checkedConvert(
              'paymentMode',
              (v) => $enumDecode(
                  _$VendorOrderPlaceInputPaymentModeEnumEnumMap, v)),
          items: $checkedConvert(
              'items',
              (v) => (v as List<dynamic>)
                  .map(
                      (e) => OrderLineInput.fromJson(e as Map<String, dynamic>))
                  .toList()),
          expectedTotalPaise:
              $checkedConvert('expectedTotalPaise', (v) => v as String),
          vendorCustomerId:
              $checkedConvert('vendorCustomerId', (v) => v as String),
          address: $checkedConvert('address',
              (v) => VendorOrderAddress.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorOrderPlaceInputToJson(
        VendorOrderPlaceInput instance) =>
    <String, dynamic>{
      'deliveryDate': instance.deliveryDate.toIso8601String(),
      'timeSlot': instance.timeSlot,
      'paymentMode':
          _$VendorOrderPlaceInputPaymentModeEnumEnumMap[instance.paymentMode]!,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'expectedTotalPaise': instance.expectedTotalPaise,
      'vendorCustomerId': instance.vendorCustomerId,
      'address': instance.address.toJson(),
    };

const _$VendorOrderPlaceInputPaymentModeEnumEnumMap = {
  VendorOrderPlaceInputPaymentModeEnum.POD_CASH: 'POD_CASH',
  VendorOrderPlaceInputPaymentModeEnum.POD_UPI: 'POD_UPI',
};
