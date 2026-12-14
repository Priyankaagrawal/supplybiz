// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_version.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseVersion _$ExpenseVersionFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ExpenseVersion',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['version'],
        );
        final val = ExpenseVersion(
          version: $checkedConvert('version', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$ExpenseVersionToJson(ExpenseVersion instance) =>
    <String, dynamic>{
      'version': instance.version,
    };
