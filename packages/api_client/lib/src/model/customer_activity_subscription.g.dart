// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_activity_subscription.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerActivitySubscription _$CustomerActivitySubscriptionFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerActivitySubscription',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'id',
            'productName',
            'status',
            'qty',
            'effectiveFrom'
          ],
        );
        final val = CustomerActivitySubscription(
          id: $checkedConvert('id', (v) => v as String),
          productName: $checkedConvert('productName', (v) => v as String),
          status: $checkedConvert('status', (v) => v as String),
          qty: $checkedConvert('qty', (v) => (v as num).toInt()),
          effectiveFrom: $checkedConvert(
              'effectiveFrom', (v) => DateTime.parse(v as String)),
        );
        return val;
      },
    );

Map<String, dynamic> _$CustomerActivitySubscriptionToJson(
        CustomerActivitySubscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productName': instance.productName,
      'status': instance.status,
      'qty': instance.qty,
      'effectiveFrom': instance.effectiveFrom.toIso8601String(),
    };
