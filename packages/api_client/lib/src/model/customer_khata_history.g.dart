// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_khata_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerKhataHistory _$CustomerKhataHistoryFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerKhataHistory',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['items', 'total'],
        );
        final val = CustomerKhataHistory(
          items: $checkedConvert(
              'items',
              (v) => (v as List<dynamic>)
                  .map((e) => CustomerKhataTransaction.fromJson(
                      e as Map<String, dynamic>))
                  .toList()),
          total: $checkedConvert('total', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$CustomerKhataHistoryToJson(
        CustomerKhataHistory instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'total': instance.total,
    };
