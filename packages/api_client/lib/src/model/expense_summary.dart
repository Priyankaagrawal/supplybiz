//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'expense_summary.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseSummary {
  /// Returns a new [ExpenseSummary] instance.
  ExpenseSummary({
    required this.totalPaise,
    required this.orderPaise,
    required this.subscriptionPaise,
    required this.manualPaise,
    required this.upcomingPaise,
    required this.upcomingCount,
  });

  @JsonKey(
    name: r'totalPaise',
    required: true,
    includeIfNull: false,
  )
  final String totalPaise;

  @JsonKey(
    name: r'orderPaise',
    required: true,
    includeIfNull: false,
  )
  final String orderPaise;

  @JsonKey(
    name: r'subscriptionPaise',
    required: true,
    includeIfNull: false,
  )
  final String subscriptionPaise;

  @JsonKey(
    name: r'manualPaise',
    required: true,
    includeIfNull: false,
  )
  final String manualPaise;

  @JsonKey(
    name: r'upcomingPaise',
    required: true,
    includeIfNull: false,
  )
  final String upcomingPaise;

  @JsonKey(
    name: r'upcomingCount',
    required: true,
    includeIfNull: false,
  )
  final int upcomingCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseSummary &&
          other.totalPaise == totalPaise &&
          other.orderPaise == orderPaise &&
          other.subscriptionPaise == subscriptionPaise &&
          other.manualPaise == manualPaise &&
          other.upcomingPaise == upcomingPaise &&
          other.upcomingCount == upcomingCount;

  @override
  int get hashCode =>
      totalPaise.hashCode +
      orderPaise.hashCode +
      subscriptionPaise.hashCode +
      manualPaise.hashCode +
      upcomingPaise.hashCode +
      upcomingCount.hashCode;

  factory ExpenseSummary.fromJson(Map<String, dynamic> json) =>
      _$ExpenseSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
