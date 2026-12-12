// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_activity_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerActivityOrder _$CustomerActivityOrderFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerActivityOrder',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'id',
            'orderNo',
            'status',
            'deliveryDate',
            'totalPaise'
          ],
        );
        final val = CustomerActivityOrder(
          id: $checkedConvert('id', (v) => v as String),
          orderNo: $checkedConvert('orderNo', (v) => v as String),
          status: $checkedConvert('status', (v) => v as String),
          deliveryDate: $checkedConvert(
              'deliveryDate', (v) => DateTime.parse(v as String)),
          totalPaise: $checkedConvert('totalPaise', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$CustomerActivityOrderToJson(
        CustomerActivityOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderNo': instance.orderNo,
      'status': instance.status,
      'deliveryDate': instance.deliveryDate.toIso8601String(),
      'totalPaise': instance.totalPaise,
    };
