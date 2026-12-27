//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/customer_khata_transaction.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_khata_history.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerKhataHistory {
  /// Returns a new [CustomerKhataHistory] instance.
  CustomerKhataHistory({
    required this.items,
    required this.total,
  });

  @JsonKey(
    name: r'items',
    required: true,
    includeIfNull: false,
  )
  final List<CustomerKhataTransaction> items;

  @JsonKey(
    name: r'total',
    required: true,
    includeIfNull: false,
  )
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerKhataHistory &&
          other.items == items &&
          other.total == total;

  @override
  int get hashCode => items.hashCode + total.hashCode;

  factory CustomerKhataHistory.fromJson(Map<String, dynamic> json) =>
      _$CustomerKhataHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerKhataHistoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
