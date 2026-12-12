// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_slot_cutoff.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliverySlotCutoff _$DeliverySlotCutoffFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'DeliverySlotCutoff',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['timeSlot', 'cutoff'],
        );
        final val = DeliverySlotCutoff(
          timeSlot: $checkedConvert('timeSlot', (v) => v as String),
          cutoff: $checkedConvert('cutoff', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$DeliverySlotCutoffToJson(DeliverySlotCutoff instance) =>
    <String, dynamic>{
      'timeSlot': instance.timeSlot,
      'cutoff': instance.cutoff,
    };
