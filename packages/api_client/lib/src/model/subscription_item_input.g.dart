// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_item_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionItemInput _$SubscriptionItemInputFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'SubscriptionItemInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['productId', 'qty'],
        );
        final val = SubscriptionItemInput(
          productId: $checkedConvert('productId', (v) => v as String),
          qty: $checkedConvert('qty', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$SubscriptionItemInputToJson(
        SubscriptionItemInput instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'qty': instance.qty,
    };
