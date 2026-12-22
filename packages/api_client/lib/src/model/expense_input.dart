//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'expense_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseInput {
  /// Returns a new [ExpenseInput] instance.
  ExpenseInput({
    this.kind,
    required this.amountPaise,
    required this.date,
    required this.category,
    required this.note,
  });

  /// Defaults to EXPENSE on create; omission on edit preserves the saved kind.
  @JsonKey(
    name: r'kind',
    required: false,
    includeIfNull: false,
  )
  final ExpenseInputKindEnum? kind;

  @JsonKey(
    name: r'amountPaise',
    required: true,
    includeIfNull: false,
  )
  final String amountPaise;

  @JsonKey(
    name: r'date',
    required: true,
    includeIfNull: false,
  )
  final String date;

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseInput &&
          other.kind == kind &&
          other.amountPaise == amountPaise &&
          other.date == date &&
          other.category == category &&
          other.note == note;

  @override
  int get hashCode =>
      kind.hashCode +
      amountPaise.hashCode +
      date.hashCode +
      category.hashCode +
      note.hashCode;

  factory ExpenseInput.fromJson(Map<String, dynamic> json) =>
      _$ExpenseInputFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Defaults to EXPENSE on create; omission on edit preserves the saved kind.
enum ExpenseInputKindEnum {
  @JsonValue(r'EXPENSE')
  EXPENSE(r'EXPENSE'),
  @JsonValue(r'EARNING')
  EARNING(r'EARNING');

  const ExpenseInputKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
