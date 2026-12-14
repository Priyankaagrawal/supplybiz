// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_item_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionItemRecord _$SubscriptionItemRecordFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'SubscriptionItemRecord',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'productId',
            'qty',
            'productName',
            'unitPricePaise',
            'moq'
          ],
        );
        final val = SubscriptionItemRecord(
          productId: $checkedConvert('productId', (v) => v as String),
          qty: $checkedConvert('qty', (v) => (v as num).toInt()),
          productName: $checkedConvert('productName', (v) => v as String),
          unitPricePaise: $checkedConvert('unitPricePaise', (v) => v as String),
          moq: $checkedConvert('moq', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$SubscriptionItemRecordToJson(
        SubscriptionItemRecord instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'qty': instance.qty,
      'productName': instance.productName,
      'unitPricePaise': instance.unitPricePaise,
      'moq': instance.moq,
    };
