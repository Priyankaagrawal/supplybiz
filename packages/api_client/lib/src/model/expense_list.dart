//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/expense_record.dart';
import 'package:supplybiz_api_client/src/model/expense_summary.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_list.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseList {
  /// Returns a new [ExpenseList] instance.
  ExpenseList({
    required this.businessDate,
    required this.month,
    required this.summary,
    required this.items,
    required this.total,
  });

  @JsonKey(
    name: r'businessDate',
    required: true,
    includeIfNull: false,
  )
  final String businessDate;

  @JsonKey(
    name: r'month',
    required: true,
    includeIfNull: false,
  )
  final String month;

  @JsonKey(
    name: r'summary',
    required: true,
    includeIfNull: false,
  )
  final ExpenseSummary summary;

  @JsonKey(
    name: r'items',
    required: true,
    includeIfNull: false,
  )
  final List<ExpenseRecord> items;

  @JsonKey(
    name: r'total',
    required: true,
    includeIfNull: false,
  )
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseList &&
          other.businessDate == businessDate &&
          other.month == month &&
          other.summary == summary &&
          other.items == items &&
          other.total == total;

  @override
  int get hashCode =>
      businessDate.hashCode +
      month.hashCode +
      summary.hashCode +
      items.hashCode +
      total.hashCode;

  factory ExpenseList.fromJson(Map<String, dynamic> json) =>
      _$ExpenseListFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
