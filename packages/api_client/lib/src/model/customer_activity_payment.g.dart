// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_activity_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerActivityPayment _$CustomerActivityPaymentFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerActivityPayment',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'id',
            'receivedOn',
            'method',
            'source',
            'amountPaise'
          ],
        );
        final val = CustomerActivityPayment(
          id: $checkedConvert('id', (v) => v as String),
          receivedOn:
              $checkedConvert('receivedOn', (v) => DateTime.parse(v as String)),
          method: $checkedConvert('method', (v) => v as String),
          source_: $checkedConvert(
              'source',
              (v) =>
                  $enumDecode(_$CustomerActivityPaymentSource_EnumEnumMap, v)),
          amountPaise: $checkedConvert('amountPaise', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'source_': 'source'},
    );

Map<String, dynamic> _$CustomerActivityPaymentToJson(
        CustomerActivityPayment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'receivedOn': instance.receivedOn.toIso8601String(),
      'method': instance.method,
      'source': _$CustomerActivityPaymentSource_EnumEnumMap[instance.source_]!,
      'amountPaise': instance.amountPaise,
    };

const _$CustomerActivityPaymentSource_EnumEnumMap = {
  CustomerActivityPaymentSource_Enum.PAYMENT: 'PAYMENT',
  CustomerActivityPaymentSource_Enum.POS: 'POS',
  CustomerActivityPaymentSource_Enum.CLAIM: 'CLAIM',
};
