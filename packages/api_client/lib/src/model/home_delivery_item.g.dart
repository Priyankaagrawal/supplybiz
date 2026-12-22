// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_delivery_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeDeliveryItem _$HomeDeliveryItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'HomeDeliveryItem',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['productId', 'name', 'qty'],
        );
        final val = HomeDeliveryItem(
          productId: $checkedConvert('productId', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          qty: $checkedConvert('qty', (v) => (v as num).toInt()),
          unitValue: $checkedConvert('unitValue', (v) => v as String?),
          unitType: $checkedConvert('unitType', (v) => v as String?),
          imageMediaId: $checkedConvert('imageMediaId', (v) => v as String?),
        );
        return val;
      },
    );

Map<String, dynamic> _$HomeDeliveryItemToJson(HomeDeliveryItem instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'name': instance.name,
      'qty': instance.qty,
      if (instance.unitValue case final value?) 'unitValue': value,
      if (instance.unitType case final value?) 'unitType': value,
      if (instance.imageMediaId case final value?) 'imageMediaId': value,
    };
