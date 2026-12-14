// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseInput _$ExpenseInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ExpenseInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['amountPaise', 'date', 'category', 'note'],
        );
        final val = ExpenseInput(
          amountPaise: $checkedConvert('amountPaise', (v) => v as String),
          date: $checkedConvert('date', (v) => v as String),
          category: $checkedConvert('category', (v) => v as String),
          note: $checkedConvert('note', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$ExpenseInputToJson(ExpenseInput instance) =>
    <String, dynamic>{
      'amountPaise': instance.amountPaise,
      'date': instance.date,
      'category': instance.category,
      'note': instance.note,
    };
