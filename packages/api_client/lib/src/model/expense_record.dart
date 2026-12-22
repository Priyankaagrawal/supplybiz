//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'expense_record.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseRecord {
  /// Returns a new [ExpenseRecord] instance.
  ExpenseRecord({
    this.kind,
    required this.id,
    required this.source_,
    required this.date,
    required this.amountPaise,
    required this.category,
    required this.note,
    required this.version,
    required this.orderId,
    required this.orderNo,
    required this.vendorName,
    required this.upcoming,
  });

  /// App purchases are always EXPENSE.
  @JsonKey(
    name: r'kind',
    required: false,
    includeIfNull: false,
  )
  final ExpenseRecordKindEnum? kind;

  @JsonKey(
    name: r'id',
    required: true,
    includeIfNull: false,
  )
  final String id;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
  )
  final ExpenseRecordSource_Enum source_;

  @JsonKey(
    name: r'date',
    required: true,
    includeIfNull: false,
  )
  final String date;

  /// Exact integer paise as a decimal string.
  @JsonKey(
    name: r'amountPaise',
    required: true,
    includeIfNull: false,
  )
  final String amountPaise;

  @JsonKey(
    name: r'category',
    required: true,
    includeIfNull: false,
  )
  final String category;

  @JsonKey(
    name: r'note',
    required: true,
    includeIfNull: false,
  )
  final String note;

  @JsonKey(
    name: r'version',
    required: true,
    includeIfNull: true,
  )
  final int? version;

  @JsonKey(
    name: r'orderId',
    required: true,
    includeIfNull: true,
  )
  final String? orderId;

  @JsonKey(
    name: r'orderNo',
    required: true,
    includeIfNull: true,
  )
  final String? orderNo;

  @JsonKey(
    name: r'vendorName',
    required: true,
    includeIfNull: true,
  )
  final String? vendorName;

  @JsonKey(
    name: r'upcoming',
    required: true,
    includeIfNull: false,
  )
  final bool upcoming;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseRecord &&
          other.kind == kind &&
          other.id == id &&
          other.source_ == source_ &&
          other.date == date &&
          other.amountPaise == amountPaise &&
          other.category == category &&
          other.note == note &&
          other.version == version &&
          other.orderId == orderId &&
          other.orderNo == orderNo &&
          other.vendorName == vendorName &&
          other.upcoming == upcoming;

  @override
  int get hashCode =>
      kind.hashCode +
      id.hashCode +
      source_.hashCode +
      date.hashCode +
      amountPaise.hashCode +
      category.hashCode +
      note.hashCode +
      (version == null ? 0 : version.hashCode) +
      (orderId == null ? 0 : orderId.hashCode) +
      (orderNo == null ? 0 : orderNo.hashCode) +
      (vendorName == null ? 0 : vendorName.hashCode) +
      upcoming.hashCode;

  factory ExpenseRecord.fromJson(Map<String, dynamic> json) =>
      _$ExpenseRecordFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseRecordToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// App purchases are always EXPENSE.
enum ExpenseRecordKindEnum {
  @JsonValue(r'EXPENSE')
  EXPENSE(r'EXPENSE'),
  @JsonValue(r'EARNING')
  EARNING(r'EARNING');

  const ExpenseRecordKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ExpenseRecordSource_Enum {
  @JsonValue(r'ORDER')
  ORDER(r'ORDER'),
  @JsonValue(r'SUBSCRIPTION')
  SUBSCRIPTION(r'SUBSCRIPTION'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL');

  const ExpenseRecordSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
