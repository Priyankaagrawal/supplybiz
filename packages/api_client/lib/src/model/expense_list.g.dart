// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseList _$ExpenseListFromJson(Map<String, dynamic> json) => $checkedCreate(
      'ExpenseList',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'businessDate',
            'month',
            'summary',
            'items',
            'total'
          ],
        );
        final val = ExpenseList(
          businessDate: $checkedConvert('businessDate', (v) => v as String),
          month: $checkedConvert('month', (v) => v as String),
          summary: $checkedConvert('summary',
              (v) => ExpenseSummary.fromJson(v as Map<String, dynamic>)),
          items: $checkedConvert(
              'items',
              (v) => (v as List<dynamic>)
                  .map((e) => ExpenseRecord.fromJson(e as Map<String, dynamic>))
                  .toList()),
          total: $checkedConvert('total', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$ExpenseListToJson(ExpenseList instance) =>
    <String, dynamic>{
      'businessDate': instance.businessDate,
      'month': instance.month,
      'summary': instance.summary.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'total': instance.total,
    };
