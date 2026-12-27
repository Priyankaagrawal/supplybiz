//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_khata_transaction.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerKhataTransaction {
  /// Returns a new [CustomerKhataTransaction] instance.
  CustomerKhataTransaction({
    required this.id,
    required this.accountId,
    required this.kind,
    required this.accountName,
    required this.direction,
    required this.amountPaise,
    required this.entryDate,
    required this.note,
    required this.isReversal,
  });

  @JsonKey(
    name: r'id',
    required: true,
    includeIfNull: false,
  )
  final String id;

  /// Vendor ID or personal contact ID for the existing account Details route.
  @JsonKey(
    name: r'accountId',
    required: true,
    includeIfNull: false,
  )
  final String accountId;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
  )
  final CustomerKhataTransactionKindEnum kind;

  @JsonKey(
    name: r'accountName',
    required: true,
    includeIfNull: false,
  )
  final String accountName;

  /// Persisted ledger/personal direction; not payment-provider verification.
  @JsonKey(
    name: r'direction',
    required: true,
    includeIfNull: false,
  )
  final CustomerKhataTransactionDirectionEnum direction;

  /// Positive integer paise, without conversion to floating point.
  @JsonKey(
    name: r'amountPaise',
    required: true,
    includeIfNull: false,
  )
  final String amountPaise;

  @JsonKey(
    name: r'entryDate',
    required: true,
    includeIfNull: false,
  )
  final DateTime entryDate;

  @JsonKey(
    name: r'note',
    required: true,
    includeIfNull: false,
  )
  final String note;

  @JsonKey(
    name: r'isReversal',
    required: true,
    includeIfNull: false,
  )
  final bool isReversal;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerKhataTransaction &&
          other.id == id &&
          other.accountId == accountId &&
          other.kind == kind &&
          other.accountName == accountName &&
          other.direction == direction &&
          other.amountPaise == amountPaise &&
          other.entryDate == entryDate &&
          other.note == note &&
          other.isReversal == isReversal;

  @override
  int get hashCode =>
      id.hashCode +
      accountId.hashCode +
      kind.hashCode +
      accountName.hashCode +
      direction.hashCode +
      amountPaise.hashCode +
      entryDate.hashCode +
      note.hashCode +
      isReversal.hashCode;

  factory CustomerKhataTransaction.fromJson(Map<String, dynamic> json) =>
      _$CustomerKhataTransactionFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerKhataTransactionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustomerKhataTransactionKindEnum {
  @JsonValue(r'VENDOR')
  VENDOR(r'VENDOR'),
  @JsonValue(r'PERSONAL')
  PERSONAL(r'PERSONAL');

  const CustomerKhataTransactionKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Persisted ledger/personal direction; not payment-provider verification.
enum CustomerKhataTransactionDirectionEnum {
  @JsonValue(r'DEBIT')
  DEBIT(r'DEBIT'),
  @JsonValue(r'CREDIT')
  CREDIT(r'CREDIT'),
  @JsonValue(r'GAVE')
  GAVE(r'GAVE'),
  @JsonValue(r'GOT')
  GOT(r'GOT');

  const CustomerKhataTransactionDirectionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
