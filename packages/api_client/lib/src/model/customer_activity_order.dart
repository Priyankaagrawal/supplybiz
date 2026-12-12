//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_activity_order.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerActivityOrder {
  /// Returns a new [CustomerActivityOrder] instance.
  CustomerActivityOrder({
    required this.id,
    required this.orderNo,
    required this.status,
    required this.deliveryDate,
    required this.totalPaise,
  });

  @JsonKey(
    name: r'id',
    required: true,
    includeIfNull: false,
  )
  final String id;

  @JsonKey(
    name: r'orderNo',
    required: true,
    includeIfNull: false,
  )
  final String orderNo;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
  )
  final String status;

  @JsonKey(
    name: r'deliveryDate',
    required: true,
    includeIfNull: false,
  )
  final DateTime deliveryDate;

  @JsonKey(
    name: r'totalPaise',
    required: true,
    includeIfNull: false,
  )
  final String totalPaise;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerActivityOrder &&
          other.id == id &&
          other.orderNo == orderNo &&
          other.status == status &&
          other.deliveryDate == deliveryDate &&
          other.totalPaise == totalPaise;

  @override
  int get hashCode =>
      id.hashCode +
      orderNo.hashCode +
      status.hashCode +
      deliveryDate.hashCode +
      totalPaise.hashCode;

  factory CustomerActivityOrder.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivityOrderFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivityOrderToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
