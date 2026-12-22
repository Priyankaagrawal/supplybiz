//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'expense_patch.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpensePatch {
  /// Returns a new [ExpensePatch] instance.
  ExpensePatch({
    this.kind,
    required this.amountPaise,
    required this.date,
    required this.category,
    required this.note,
    required this.version,
  });

  /// Defaults to EXPENSE on create; omission on edit preserves the saved kind.
  @JsonKey(
    name: r'kind',
    required: false,
    includeIfNull: false,
  )
  final ExpensePatchKindEnum? kind;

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

  // minimum: 1
  // maximum: 2147483647
  @JsonKey(
    name: r'version',
    required: true,
    includeIfNull: false,
  )
  final int version;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpensePatch &&
          other.kind == kind &&
          other.amountPaise == amountPaise &&
          other.date == date &&
          other.category == category &&
          other.note == note &&
          other.version == version;

  @override
  int get hashCode =>
      kind.hashCode +
      amountPaise.hashCode +
      date.hashCode +
      category.hashCode +
      note.hashCode +
      version.hashCode;

  factory ExpensePatch.fromJson(Map<String, dynamic> json) =>
      _$ExpensePatchFromJson(json);

  Map<String, dynamic> toJson() => _$ExpensePatchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Defaults to EXPENSE on create; omission on edit preserves the saved kind.
enum ExpensePatchKindEnum {
  @JsonValue(r'EXPENSE')
  EXPENSE(r'EXPENSE'),
  @JsonValue(r'EARNING')
  EARNING(r'EARNING');

  const ExpensePatchKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
