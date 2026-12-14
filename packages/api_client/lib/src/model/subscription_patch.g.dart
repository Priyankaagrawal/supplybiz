// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionPatch _$SubscriptionPatchFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'SubscriptionPatch',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['version'],
        );
        final val = SubscriptionPatch(
          version: $checkedConvert('version', (v) => (v as num).toInt()),
          items: $checkedConvert(
              'items',
              (v) => (v as List<dynamic>?)
                  ?.map((e) =>
                      SubscriptionItemInput.fromJson(e as Map<String, dynamic>))
                  .toList()),
          qty: $checkedConvert('qty', (v) => (v as num?)?.toInt()),
          weekdays: $checkedConvert('weekdays',
              (v) => (v as List<dynamic>?)?.map((e) => e as num).toList()),
          timeSlot: $checkedConvert('timeSlot', (v) => v as String?),
        );
        return val;
      },
    );

Map<String, dynamic> _$SubscriptionPatchToJson(SubscriptionPatch instance) =>
    <String, dynamic>{
      'version': instance.version,
      if (instance.items?.map((e) => e.toJson()).toList() case final value?)
        'items': value,
      if (instance.qty case final value?) 'qty': value,
      if (instance.weekdays case final value?) 'weekdays': value,
      if (instance.timeSlot case final value?) 'timeSlot': value,
    };
