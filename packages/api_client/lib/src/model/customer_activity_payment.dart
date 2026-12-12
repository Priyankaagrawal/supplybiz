//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'customer_activity_payment.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerActivityPayment {
  /// Returns a new [CustomerActivityPayment] instance.
  CustomerActivityPayment({
    required this.id,
    required this.receivedOn,
    required this.method,
    required this.source_,
    required this.amountPaise,
  });

  @JsonKey(
    name: r'id',
    required: true,
    includeIfNull: false,
  )
  final String id;

  @JsonKey(
    name: r'receivedOn',
    required: true,
    includeIfNull: false,
  )
  final DateTime receivedOn;

  @JsonKey(
    name: r'method',
    required: true,
    includeIfNull: false,
  )
  final String method;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
  )
  final CustomerActivityPaymentSource_Enum source_;

  @JsonKey(
    name: r'amountPaise',
    required: true,
    includeIfNull: false,
  )
  final String amountPaise;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerActivityPayment &&
          other.id == id &&
          other.receivedOn == receivedOn &&
          other.method == method &&
          other.source_ == source_ &&
          other.amountPaise == amountPaise;

  @override
  int get hashCode =>
      id.hashCode +
      receivedOn.hashCode +
      method.hashCode +
      source_.hashCode +
      amountPaise.hashCode;

  factory CustomerActivityPayment.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivityPaymentFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivityPaymentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustomerActivityPaymentSource_Enum {
  @JsonValue(r'PAYMENT')
  PAYMENT(r'PAYMENT'),
  @JsonValue(r'POS')
  POS(r'POS'),
  @JsonValue(r'CLAIM')
  CLAIM(r'CLAIM');

  const CustomerActivityPaymentSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
