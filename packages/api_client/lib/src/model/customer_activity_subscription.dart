//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_activity_subscription.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerActivitySubscription {
  /// Returns a new [CustomerActivitySubscription] instance.
  CustomerActivitySubscription({
    required this.id,
    required this.productName,
    required this.status,
    required this.qty,
    required this.effectiveFrom,
  });

  @JsonKey(
    name: r'id',
    required: true,
    includeIfNull: false,
  )
  final String id;

  @JsonKey(
    name: r'productName',
    required: true,
    includeIfNull: false,
  )
  final String productName;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
  )
  final String status;

  @JsonKey(
    name: r'qty',
    required: true,
    includeIfNull: false,
  )
  final int qty;

  @JsonKey(
    name: r'effectiveFrom',
    required: true,
    includeIfNull: false,
  )
  final DateTime effectiveFrom;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerActivitySubscription &&
          other.id == id &&
          other.productName == productName &&
          other.status == status &&
          other.qty == qty &&
          other.effectiveFrom == effectiveFrom;

  @override
  int get hashCode =>
      id.hashCode +
      productName.hashCode +
      status.hashCode +
      qty.hashCode +
      effectiveFrom.hashCode;

  factory CustomerActivitySubscription.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivitySubscriptionFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivitySubscriptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
