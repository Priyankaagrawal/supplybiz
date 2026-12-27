// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_khata_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerKhataTransaction _$CustomerKhataTransactionFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerKhataTransaction',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'id',
            'accountId',
            'kind',
            'accountName',
            'direction',
            'amountPaise',
            'entryDate',
            'note',
            'isReversal'
          ],
        );
        final val = CustomerKhataTransaction(
          id: $checkedConvert('id', (v) => v as String),
          accountId: $checkedConvert('accountId', (v) => v as String),
          kind: $checkedConvert('kind',
              (v) => $enumDecode(_$CustomerKhataTransactionKindEnumEnumMap, v)),
          accountName: $checkedConvert('accountName', (v) => v as String),
          direction: $checkedConvert(
              'direction',
              (v) => $enumDecode(
                  _$CustomerKhataTransactionDirectionEnumEnumMap, v)),
          amountPaise: $checkedConvert('amountPaise', (v) => v as String),
          entryDate:
              $checkedConvert('entryDate', (v) => DateTime.parse(v as String)),
          note: $checkedConvert('note', (v) => v as String),
          isReversal: $checkedConvert('isReversal', (v) => v as bool),
        );
        return val;
      },
    );

Map<String, dynamic> _$CustomerKhataTransactionToJson(
        CustomerKhataTransaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'accountId': instance.accountId,
      'kind': _$CustomerKhataTransactionKindEnumEnumMap[instance.kind]!,
      'accountName': instance.accountName,
      'direction':
          _$CustomerKhataTransactionDirectionEnumEnumMap[instance.direction]!,
      'amountPaise': instance.amountPaise,
      'entryDate': instance.entryDate.toIso8601String(),
      'note': instance.note,
      'isReversal': instance.isReversal,
    };

const _$CustomerKhataTransactionKindEnumEnumMap = {
  CustomerKhataTransactionKindEnum.VENDOR: 'VENDOR',
  CustomerKhataTransactionKindEnum.PERSONAL: 'PERSONAL',
};

const _$CustomerKhataTransactionDirectionEnumEnumMap = {
  CustomerKhataTransactionDirectionEnum.DEBIT: 'DEBIT',
  CustomerKhataTransactionDirectionEnum.CREDIT: 'CREDIT',
  CustomerKhataTransactionDirectionEnum.GAVE: 'GAVE',
  CustomerKhataTransactionDirectionEnum.GOT: 'GOT',
};
