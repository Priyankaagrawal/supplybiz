// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseRecord _$ExpenseRecordFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ExpenseRecord',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'id',
            'source',
            'date',
            'amountPaise',
            'category',
            'note',
            'version',
            'orderId',
            'orderNo',
            'vendorName',
            'upcoming'
          ],
        );
        final val = ExpenseRecord(
          kind: $checkedConvert('kind',
              (v) => $enumDecodeNullable(_$ExpenseRecordKindEnumEnumMap, v)),
          id: $checkedConvert('id', (v) => v as String),
          source_: $checkedConvert('source',
              (v) => $enumDecode(_$ExpenseRecordSource_EnumEnumMap, v)),
          date: $checkedConvert('date', (v) => v as String),
          amountPaise: $checkedConvert('amountPaise', (v) => v as String),
          category: $checkedConvert('category', (v) => v as String),
          note: $checkedConvert('note', (v) => v as String),
          version: $checkedConvert('version', (v) => (v as num?)?.toInt()),
          orderId: $checkedConvert('orderId', (v) => v as String?),
          orderNo: $checkedConvert('orderNo', (v) => v as String?),
          vendorName: $checkedConvert('vendorName', (v) => v as String?),
          upcoming: $checkedConvert('upcoming', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {'source_': 'source'},
    );

Map<String, dynamic> _$ExpenseRecordToJson(ExpenseRecord instance) =>
    <String, dynamic>{
      if (_$ExpenseRecordKindEnumEnumMap[instance.kind] case final value?)
        'kind': value,
      'id': instance.id,
      'source': _$ExpenseRecordSource_EnumEnumMap[instance.source_]!,
      'date': instance.date,
      'amountPaise': instance.amountPaise,
      'category': instance.category,
      'note': instance.note,
      'version': instance.version,
      'orderId': instance.orderId,
      'orderNo': instance.orderNo,
      'vendorName': instance.vendorName,
      'upcoming': instance.upcoming,
    };

const _$ExpenseRecordKindEnumEnumMap = {
  ExpenseRecordKindEnum.EXPENSE: 'EXPENSE',
  ExpenseRecordKindEnum.EARNING: 'EARNING',
};

const _$ExpenseRecordSource_EnumEnumMap = {
  ExpenseRecordSource_Enum.ORDER: 'ORDER',
  ExpenseRecordSource_Enum.SUBSCRIPTION: 'SUBSCRIPTION',
  ExpenseRecordSource_Enum.MANUAL: 'MANUAL',
};
