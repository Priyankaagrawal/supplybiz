// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpensePatch _$ExpensePatchFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ExpensePatch',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'amountPaise',
            'date',
            'category',
            'note',
            'version'
          ],
        );
        final val = ExpensePatch(
          amountPaise: $checkedConvert('amountPaise', (v) => v as String),
          date: $checkedConvert('date', (v) => v as String),
          category: $checkedConvert('category', (v) => v as String),
          note: $checkedConvert('note', (v) => v as String),
          version: $checkedConvert('version', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$ExpensePatchToJson(ExpensePatch instance) =>
    <String, dynamic>{
      'amountPaise': instance.amountPaise,
      'date': instance.date,
      'category': instance.category,
      'note': instance.note,
      'version': instance.version,
    };
