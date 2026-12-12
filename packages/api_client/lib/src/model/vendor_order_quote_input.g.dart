// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_order_quote_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOrderQuoteInput _$VendorOrderQuoteInputFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorOrderQuoteInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'deliveryDate',
            'timeSlot',
            'paymentMode',
            'items',
            'vendorCustomerId',
            'address'
          ],
        );
        final val = VendorOrderQuoteInput(
          deliveryDate: $checkedConvert(
              'deliveryDate', (v) => DateTime.parse(v as String)),
          timeSlot: $checkedConvert('timeSlot', (v) => v as String),
          paymentMode: $checkedConvert(
              'paymentMode',
              (v) => $enumDecode(
                  _$VendorOrderQuoteInputPaymentModeEnumEnumMap, v)),
          items: $checkedConvert(
              'items',
              (v) => (v as List<dynamic>)
                  .map(
                      (e) => OrderLineInput.fromJson(e as Map<String, dynamic>))
                  .toList()),
          vendorCustomerId:
              $checkedConvert('vendorCustomerId', (v) => v as String),
          address: $checkedConvert('address',
              (v) => VendorOrderAddress.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorOrderQuoteInputToJson(
        VendorOrderQuoteInput instance) =>
    <String, dynamic>{
      'deliveryDate': instance.deliveryDate.toIso8601String(),
      'timeSlot': instance.timeSlot,
      'paymentMode':
          _$VendorOrderQuoteInputPaymentModeEnumEnumMap[instance.paymentMode]!,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'vendorCustomerId': instance.vendorCustomerId,
      'address': instance.address.toJson(),
    };

const _$VendorOrderQuoteInputPaymentModeEnumEnumMap = {
  VendorOrderQuoteInputPaymentModeEnum.POD_CASH: 'POD_CASH',
  VendorOrderQuoteInputPaymentModeEnum.POD_UPI: 'POD_UPI',
};
