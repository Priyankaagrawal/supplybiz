// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_mutation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseMutation _$ExpenseMutationFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ExpenseMutation',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['id', 'version', 'deleted'],
        );
        final val = ExpenseMutation(
          id: $checkedConvert('id', (v) => v as String),
          version: $checkedConvert('version', (v) => (v as num).toInt()),
          deleted: $checkedConvert('deleted', (v) => v as bool),
        );
        return val;
      },
    );

Map<String, dynamic> _$ExpenseMutationToJson(ExpenseMutation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'deleted': instance.deleted,
    };
